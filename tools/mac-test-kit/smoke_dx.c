/* Standalone test in an isolated CrossOver bottle. No game process access. */
#define COBJMACROS
#include <windows.h>
#include <d3d11.h>
#include <stdio.h>
int main(void) {
    SetProcessDPIAware();
    HDC dc = GetDC(NULL);
    int dpi = GetDeviceCaps(dc, LOGPIXELSX);
    ReleaseDC(NULL, dc);
    printf("DPI=%d desktop=%dx%d\n",dpi,GetSystemMetrics(SM_CXSCREEN),GetSystemMetrics(SM_CYSCREEN));
    const char *keys[]={"CX_GRAPHICS_BACKEND","WINEMSYNC","DXMT_ENABLE_NVEXT","D3DM_ENABLE_METALFX"};
    for (int i=0;i<4;i++) {
        char s[1024]={0}; GetEnvironmentVariableA(keys[i],s,sizeof(s));
        printf("%s=%s\n",keys[i],s);
    }
    fflush(stdout);
    D3D_FEATURE_LEVEL level;
    ID3D11Device *d=NULL;
    ID3D11DeviceContext *c=NULL;
    HRESULT hr=D3D11CreateDevice(NULL,D3D_DRIVER_TYPE_HARDWARE,NULL,0,NULL,0,D3D11_SDK_VERSION,&d,&level,&c);
    printf("D3D11 hr=%08lx level=%x\n",(unsigned long)hr, SUCCEEDED(hr)?level:0);
    if(FAILED(hr)) return 2;
    D3D11_TEXTURE2D_DESC desc={16,16,1,1,DXGI_FORMAT_R8G8B8A8_UNORM,{1,0},D3D11_USAGE_DEFAULT,D3D11_BIND_RENDER_TARGET,0,0};
    ID3D11Texture2D *target=NULL,*staging=NULL;
    ID3D11RenderTargetView *rt=NULL;
    if(FAILED(ID3D11Device_CreateTexture2D(d,&desc,NULL,&target))) return 3;
    if(FAILED(ID3D11Device_CreateRenderTargetView(d,(ID3D11Resource*)target,NULL,&rt))) return 4;
    const FLOAT color[]={1,0,0,1};
    ID3D11DeviceContext_ClearRenderTargetView(c,rt,color);
    desc.Usage=D3D11_USAGE_STAGING;desc.BindFlags=0;desc.CPUAccessFlags=D3D11_CPU_ACCESS_READ;
    if(FAILED(ID3D11Device_CreateTexture2D(d,&desc,NULL,&staging))) return 5;
    ID3D11DeviceContext_CopyResource(c,(ID3D11Resource*)staging,(ID3D11Resource*)target);
    D3D11_MAPPED_SUBRESOURCE result;
    if(FAILED(ID3D11DeviceContext_Map(c,(ID3D11Resource*)staging,0,D3D11_MAP_READ,0,&result))) return 6;
    DWORD p=*(DWORD*)result.pData;
    ID3D11DeviceContext_Unmap(c,(ID3D11Resource*)staging,0);
    printf("RGBA readback=%08lx\n",(unsigned long)p);
    ID3D11RenderTargetView_Release(rt);ID3D11Texture2D_Release(staging);ID3D11Texture2D_Release(target);
    ID3D11DeviceContext_Release(c);ID3D11Device_Release(d);
    return p==0xff0000ff?0:7;
}
