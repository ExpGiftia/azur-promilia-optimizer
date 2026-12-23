#include "optimizer.h"
#include "xxmi.h"
#include <dwmapi.h>

/* The command is a fixed build resource. No game settings or user text are interpolated. */
static HANDLE deploy_manager(void) {
    HMODULE mod = GetModuleHandleW(NULL);
    HRSRC res = FindResourceW(mod, MAKEINTRESOURCEW(IDR_XXMI_SCRIPT), RT_RCDATA);
    if (!res) return NULL;
    const char *script = LockResource(LoadResource(mod, res));
    DWORD bytes = SizeofResource(mod, res);
    if (!script || !bytes || bytes > 15000 || memchr(script, '"', bytes) || memchr(script, 0, bytes))
        return NULL;
    Path sys, exe;
    UINT n = GetSystemDirectoryW(sys, CAP);
    if (!n || n >= CAP || !pathjoin(exe, sys, L"WindowsPowerShell\\v1.0\\powershell.exe")) return NULL;
    wchar_t *cmd = calloc(18000, sizeof(*cmd));
    if (!cmd) return NULL;
    STARTUPINFOW si = {.cb = sizeof(si)};
    PROCESS_INFORMATION pi = {0};
    if (SUCCEEDED(StringCchPrintfW(cmd, 18000, L"\"%s\" -NoLogo -NoProfile -NonInteractive -Command \"", exe))) {
        size_t pos = wcslen(cmd);
        int done = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, script, bytes, cmd + pos, 16000);
        if (done > 0) {
            cmd[pos + done] = '"';
            if (CreateProcessW(exe, cmd, NULL, NULL, FALSE, CREATE_NO_WINDOW, NULL, appdir, &si, &pi))
                CloseHandle(pi.hThread);
        }
    }
    free(cmd);
    return pi.hProcess;
}

static void guide_status(HWND w, DWORD code) {
    const wchar_t *key = L"xxFailed";
    switch (code) {
    case 0: key = L"xxOpened"; break;
    case 11: key = L"xxHash"; break;
    case 12: key = L"xxConfig"; break;
    case 13: key = L"xxWait"; break;
    case 14: key = L"xxRunning"; break;
    case 15: key = L"xxAdmin"; break;
    case 16: key = L"xxConsent"; break;
    case STILL_ACTIVE: key = L"xxBusy"; break;
    }
    SetDlgItemTextW(w, IDC_XXMI_STATUS, tr(key));
    EnableWindow(GetDlgItem(w, IDC_XXMI_RUN), code != STILL_ACTIVE);
}

typedef struct {
    BOOL dark;
    HBRUSH background;
    HANDLE process;
    ULONGLONG deadline;
} ManagerJob;

static INT_PTR CALLBACK manager_proc(HWND w, UINT msg, WPARAM wp, LPARAM lp) {
    ManagerJob *job = (ManagerJob *)GetWindowLongPtrW(w, DWLP_USER);
    switch (msg) {
    case WM_INITDIALOG:
        job = (ManagerJob *)lp;
        SetWindowLongPtrW(w, DWLP_USER, lp);
        DwmSetWindowAttribute(w, 20, &job->dark, sizeof(job->dark));
        SendMessageW(w, WM_SETICON, ICON_SMALL, (LPARAM)LoadIconW(GetModuleHandleW(NULL), MAKEINTRESOURCEW(100)));
        SetWindowTextW(w, tr(L"xxTitle"));
        SetDlgItemTextW(w, IDC_XXMI_INTRO, tr(L"xxIntro"));
        SetDlgItemTextW(w, IDC_XXMI_ROUTE, tr(L"xxRoute"));
        SetDlgItemTextW(w, IDC_XXMI_WARN, tr(L"xxWarn"));
        SetDlgItemTextW(w, IDC_XXMI_VIDEO, tr(L"xxVideo"));
        SetDlgItemTextW(w, IDC_XXMI_RUN, tr(L"xxRun"));
        SetDlgItemTextW(w, IDC_XXMI_SOURCE, tr(L"xxSource"));
        SetDlgItemTextW(w, IDC_XXMI_STATUS, tr(L"xxInfo"));
        SetDlgItemTextW(w, IDCANCEL, tr(L"xxClose"));
        return TRUE;
    case WM_CTLCOLORDLG:
        if (job) return (INT_PTR)job->background;
        break;
    case WM_CTLCOLORSTATIC:
        if (job) {
            BOOL note = GetDlgCtrlID((HWND)lp) == IDC_XXMI_STATUS;
            SetBkMode((HDC)wp, TRANSPARENT);
            SetTextColor((HDC)wp, job->dark ? (note ? RGB(193,195,211) : RGB(244,244,248))
                                            : (note ? RGB(80,85,107) : RGB(25,26,35)));
            return (INT_PTR)job->background;
        }
        break;
    case WM_DRAWITEM: {
        DRAWITEMSTRUCT *di = (DRAWITEMSTRUCT *)lp;
        if (!job || di->CtlType != ODT_BUTTON) break;
        wchar_t caption[110];
        GetWindowTextW(di->hwndItem, caption, COUNT(caption));
        RECT rc = di->rcItem;
        HDC dc = di->hDC;
        BOOL primary = di->CtlID == IDC_XXMI_VIDEO;
        BOOL pressed = di->itemState & ODS_SELECTED;
        COLORREF surface = primary ? RGB(64,87,214) : job->dark ? RGB(51,52,64) : RGB(224,227,239);
        COLORREF ink = (primary || job->dark) ? RGB(255,255,255) : RGB(24,25,34);
        if (di->itemState & ODS_DISABLED) ink = RGB(138,141,161);
        int saved = SaveDC(dc);
        FillRect(dc, &rc, job->background);
        SelectObject(dc, GetStockObject(NULL_PEN));
        SelectObject(dc, GetStockObject(DC_BRUSH));
        SetDCBrushColor(dc, pressed ? RGB(92,108,195) : surface);
        RoundRect(dc, rc.left, rc.top, rc.right, rc.bottom, 12, 12);
        SetBkMode(dc, TRANSPARENT);
        SetTextColor(dc, ink);
        SelectObject(dc, (HFONT)SendMessageW(w, WM_GETFONT, 0, 0));
        DrawTextW(dc, caption, -1, &rc, DT_CENTER | DT_VCENTER | DT_SINGLELINE | DT_NOPREFIX);
        if ((di->itemState & ODS_FOCUS) && !(di->itemState & ODS_NOFOCUSRECT)) {
            InflateRect(&rc, -4, -4);
            DrawFocusRect(dc, &rc);
        }
        RestoreDC(dc, saved);
        return TRUE;
    }
    case WM_COMMAND:
        switch (LOWORD(wp)) {
        case IDCANCEL:
            EndDialog(w, 0);
            return TRUE;
        case IDC_XXMI_VIDEO:
        case IDC_XXMI_SOURCE: {
            const wchar_t *url = LOWORD(wp) == IDC_XXMI_VIDEO
                ? L"https://www.bilibili.com/video/BV1831JziE5U/"
                : L"https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0";
            if ((INT_PTR)ShellExecuteW(w, L"open", url, NULL, NULL, SW_SHOWNORMAL) <= 32)
                SetDlgItemTextW(w, IDC_XXMI_STATUS, url);
            return TRUE;
        }
        case IDC_XXMI_RUN:
            if (job && !job->process) {
                job->process = deploy_manager();
                job->deadline = GetTickCount64() + WAIT_ELEVATED_MS;
                if (job->process && SetTimer(w, 1, 350, NULL)) guide_status(w, STILL_ACTIVE);
                else {
                    if (job->process) CloseHandle(job->process);
                    job->process = NULL;
                    guide_status(w, 10);
                }
            }
            return TRUE;
        }
        break;
    case WM_TIMER:
        if (job && job->process && wp == 1) {
            DWORD rc = 10;
            GetExitCodeProcess(job->process, &rc);
            if (rc == STILL_ACTIVE && GetTickCount64() < job->deadline) return TRUE;
            KillTimer(w, 1);
            CloseHandle(job->process);
            job->process = NULL;
            guide_status(w, rc == STILL_ACTIVE ? 13 : rc);
            return TRUE;
        }
        break;
    case WM_DESTROY:
        if (job && job->process) CloseHandle(job->process);
        break;
    }
    return FALSE;
}

int xxmi_guide(HWND owner, BOOL dark) {
    ManagerJob job = {0};
    job.dark = dark;
    job.background = CreateSolidBrush(dark ? RGB(30,30,36) : RGB(248,249,253));
    INT_PTR result = DialogBoxParamW(GetModuleHandleW(NULL), MAKEINTRESOURCEW(IDD_XXMI), owner,
                                     manager_proc, (LPARAM)&job);
    DeleteObject(job.background);
    return result < 0 ? 1 : 0;
}
