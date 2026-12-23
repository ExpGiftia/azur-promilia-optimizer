// Independent D3D11 and D3D12 capability check. No game access or DLL replacements.
#include <windows.h>
#include <dxgi1_4.h>
#include <d3d11.h>
#include <d3d12.h>
#include <cstdio>
#include <nvsdk_ngx.h>
int main() {
    IDXGIFactory1 *factory=nullptr;
    if(FAILED(CreateDXGIFactory1(IID_PPV_ARGS(&factory))))return 2;
    IDXGIAdapter1 *adapter=nullptr;
    if(FAILED(factory->EnumAdapters1(0,&adapter)))return 3;
    DXGI_ADAPTER_DESC1 desc={};
    adapter->GetDesc1(&desc);
    printf("adapter vendor=%04x device=%04x\n",desc.VendorId,desc.DeviceId);
    wchar_t tmp[MAX_PATH];GetTempPathW(MAX_PATH,tmp);
    NVSDK_NGX_FeatureDiscoveryInfo q={};
    q.SDKVersion=NVSDK_NGX_Version_API;
    q.Identifier.IdentifierType=NVSDK_NGX_Application_Identifier_Type_Project_Id;
    q.Identifier.v.ProjectDesc={"0758a10f-9265-4185-8f72-4643a7d226e0",NVSDK_NGX_ENGINE_TYPE_CUSTOM,"1.0"};
    q.ApplicationDataPath=tmp;
    bool nr=false;
    for(int api=11;api<=12;api++){
        bool deviceOK;
        if(api==12){
            HMODULE module=LoadLibraryExW(L"d3d12.dll",nullptr,LOAD_LIBRARY_SEARCH_SYSTEM32);
            auto make=module?(PFN_D3D12_CREATE_DEVICE)GetProcAddress(module,"D3D12CreateDevice"):nullptr;
            deviceOK=make && SUCCEEDED(make(adapter,D3D_FEATURE_LEVEL_11_0,__uuidof(ID3D12Device),nullptr));
        }else{
            deviceOK=SUCCEEDED(D3D11CreateDevice(adapter,D3D_DRIVER_TYPE_UNKNOWN,nullptr,0,nullptr,0,D3D11_SDK_VERSION,nullptr,nullptr,nullptr));
        }
        printf("D3D%d device available=%d\n",api,deviceOK);
        if(!deviceOK)continue;
        NVSDK_NGX_Feature features[]={NVSDK_NGX_Feature_SuperSampling,NVSDK_NGX_Feature_Reserved18};
        for(auto f:features) {
            q.FeatureID=f;
            NVSDK_NGX_FeatureRequirement out={};
            auto r=api==11 ? NVSDK_NGX_D3D11_GetFeatureRequirements(adapter,&q,&out) :
                             NVSDK_NGX_D3D12_GetFeatureRequirements(adapter,&q,&out);
            printf("D3D%d feature=%d result=%08x",api,int(f),unsigned(r));
            if(r==NVSDK_NGX_Result_Success) {
                printf(" flags=%08x",unsigned(out.FeatureSupported));
                if(int(f)==18 && !out.FeatureSupported)nr=true;
            }
            puts("");fflush(stdout);
        }
    }
    adapter->Release(); factory->Release();
    puts(nr?"NR requirements reported available. Execution still unverified.":"NR not confirmed.");
    return nr?0:4;
}
