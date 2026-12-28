#include "optimizer.h"
#if defined(AP_SIGNED_RELEASE) && !MAINLAND
#include <bcrypt.h>
#pragma comment(lib, "bcrypt.lib")

// Release-only. No path, key, algorithm or command is taken from the package manifest.
static const char *const files[] = {
#include "intl-files.inc"
};
static const char *const locales[] = {"en","ja","zh-TW"};
static const struct {
    BCRYPT_ECCKEY_BLOB header;
    BYTE xy[64];
} pinned = {{BCRYPT_ECDSA_PUBLIC_P256_MAGIC,32},{
    46,78,178,112,98,78,134,151,143,89,28,65,152,26,125,83,
    234,231,109,62,113,209,27,173,25,76,158,86,107,105,229,123,
    47,27,95,30,4,225,53,247,237,75,97,31,95,11,192,23,
    49,197,190,109,156,228,3,120,34,39,214,16,9,68,242,152
}};

static HANDLE regular(const wchar_t *path, DWORD limit, DWORD *size) {
    HANDLE h = CreateFileW(path,GENERIC_READ,FILE_SHARE_READ,NULL,OPEN_EXISTING,
                           FILE_FLAG_OPEN_REPARSE_POINT | FILE_FLAG_SEQUENTIAL_SCAN,NULL);
    if (h == INVALID_HANDLE_VALUE) return h;
    BY_HANDLE_FILE_INFORMATION st;
    if (GetFileType(h) != FILE_TYPE_DISK || !GetFileInformationByHandle(h,&st) ||
        (st.dwFileAttributes & (FILE_ATTRIBUTE_DIRECTORY | FILE_ATTRIBUTE_REPARSE_POINT)) ||
        st.nFileSizeHigh || st.nFileSizeLow > limit) {
        CloseHandle(h);
        return INVALID_HANDLE_VALUE;
    }
    *size = st.nFileSizeLow;
    return h;
}

static BOOL read_small(const wchar_t *name, BYTE *data, DWORD cap, DWORD *length) {
    Path path;
    if (!pathjoin(path,appdir,name)) return FALSE;
    HANDLE h=regular(path,cap,length);
    if (h == INVALID_HANDLE_VALUE) return FALSE;
    DWORD n=0;
    BOOL ok=*length && ReadFile(h,data,*length,&n,NULL) && n==*length;
    CloseHandle(h);
    return ok;
}

static BOOL signed_manifest(BCRYPT_ALG_HANDLE sha, BYTE *data, DWORD length) {
    BYTE sig[64], hash[32];
    DWORD n=0;
    BCRYPT_ALG_HANDLE alg=NULL;
    BCRYPT_KEY_HANDLE key=NULL;
    BOOL ok = read_small(L"Release.manifest.sig",sig,sizeof sig,&n) && n==sizeof sig &&
        BCryptHash(sha,NULL,0,data,length,hash,sizeof hash)==0 &&
        BCryptOpenAlgorithmProvider(&alg,BCRYPT_ECDSA_P256_ALGORITHM,NULL,0)==0 &&
        BCryptImportKeyPair(alg,NULL,BCRYPT_ECCPUBLIC_BLOB,&key,(PUCHAR)&pinned,sizeof pinned,0)==0 &&
        BCryptVerifySignature(key,NULL,hash,sizeof hash,sig,n,0)==0;
    if (key) BCryptDestroyKey(key);
    if (alg) BCryptCloseAlgorithmProvider(alg,0);
    return ok;
}

static BOOL digest_file(BCRYPT_ALG_HANDLE sha, const char *name, BYTE hash[32], DWORD *length) {
    Path path, rel;
    if (!MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,name,-1,rel,CAP)) return FALSE;
    for (wchar_t *p=rel; *p; p++) {
        if (*p!=L'/') continue;
        *p=0;
        if (!pathjoin(path,appdir,rel)) return FALSE;
        DWORD a=GetFileAttributesW(path);
        if (a==INVALID_FILE_ATTRIBUTES || !(a&FILE_ATTRIBUTE_DIRECTORY) || (a&FILE_ATTRIBUTE_REPARSE_POINT))
            return FALSE;
        *p=L'\\';
    }
    if (!pathjoin(path,appdir,rel) || (!strcmp(name,"Optimizer.exe") && _wcsicmp(self,path))) return FALSE;
    HANDLE h=regular(path,128*1024*1024,length);
    if (h==INVALID_HANDLE_VALUE) return FALSE;
    BCRYPT_HASH_HANDLE ctx=NULL;
    BOOL ok=BCryptCreateHash(sha,&ctx,NULL,0,NULL,0,0)==0;
    BYTE buf[65536];
    DWORD pos=0;
    while (ok && pos<*length) {
        DWORD n=0;
        ok=ReadFile(h,buf,sizeof buf,&n,NULL) && n>0 && BCryptHashData(ctx,buf,n,0)==0;
        pos+=n;
    }
    ok=ok && pos==*length && BCryptFinishHash(ctx,hash,32,0)==0;
    if (ctx) BCryptDestroyHash(ctx);
    CloseHandle(h);
    return ok;
}

static BOOL check_files(BCRYPT_ALG_HANDLE sha) {
    BYTE manifest[32768];
    DWORD length=0;
    if (!read_small(L"Release.manifest",manifest,sizeof manifest,&length) ||
        !signed_manifest(sha,manifest,length)) return FALSE;
    char row[2048];
    int n=sprintf_s(row,sizeof row,"AP-INTL-ES256-V1\t%d.%d.%d\t15\twindows-x64\t%s\n",
                    OPT_MAJOR,OPT_MINOR,OPT_PATCH,locales[DEFAULT_LANGUAGE]);
    if (n<=0 || (DWORD)n>length || memcmp(manifest,row,n)) return FALSE;
    DWORD pos=n;
    for (size_t i=0; i<COUNT(files); i++) {
        BYTE digest[32];
        DWORD size=0;
        if (!digest_file(sha,files[i],digest,&size)) return FALSE;
        char hex[65];
        for (size_t j=0;j<32;j++) sprintf_s(hex+j*2,3,"%02x",(unsigned)digest[j]);
        n=sprintf_s(row,sizeof row,"%s\t%lu\t%s\n",files[i],size,hex);
        if (n<=0 || (DWORD)n>length-pos || memcmp(manifest+pos,row,n)) return FALSE;
        pos+=n;
    }
    return pos==length;
}

BOOL check_release(void) {
    BCRYPT_ALG_HANDLE sha=NULL;
    if (BCryptOpenAlgorithmProvider(&sha,BCRYPT_SHA256_ALGORITHM,NULL,0)!=0) return FALSE;
    BOOL ok=check_files(sha);
    BCryptCloseAlgorithmProvider(sha,0);
    return ok;
}
#endif
