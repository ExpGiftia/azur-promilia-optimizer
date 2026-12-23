// Independent D3D11 program. Link the official NGX SDK locally. No game DLLs.
#include <windows.h>
#include <d3d11.h>
#include <cstdio>
#include <nvsdk_ngx_helpers_d3d.h>
#define NX(label,call) do {auto result=(call);printf("%s=%08x\n",label,(unsigned)result);fflush(stdout);if(NVSDK_NGX_FAILED(result)) return 3;}while(0)
int main(int argc,char **argv){
    ID3D11Device* d=nullptr;
    ID3D11DeviceContext* c=nullptr;
    if(FAILED(D3D11CreateDevice(nullptr,D3D_DRIVER_TYPE_HARDWARE,nullptr,0,nullptr,0,D3D11_SDK_VERSION,&d,nullptr,&c))) return 2;
    wchar_t temp[MAX_PATH];
    GetTempPathW(MAX_PATH,temp);
    if(argc==2 && !strcmp(argv[1],"--requirements")){
        IDXGIDevice* dx=nullptr; IDXGIAdapter* adapter=nullptr;
        if(FAILED(d->QueryInterface(IID_PPV_ARGS(&dx)))||FAILED(dx->GetAdapter(&adapter)))return 9;
        NVSDK_NGX_FeatureDiscoveryInfo query={};
        query.SDKVersion=NVSDK_NGX_Version_API;
        query.Identifier.IdentifierType=NVSDK_NGX_Application_Identifier_Type_Project_Id;
        query.Identifier.v.ProjectDesc={"0758a10f-9265-4185-8f72-4643a7d226e0",NVSDK_NGX_ENGINE_TYPE_CUSTOM,"1.0"};
        query.ApplicationDataPath=temp;
        NVSDK_NGX_Feature features[]={NVSDK_NGX_Feature_SuperSampling,NVSDK_NGX_Feature_Reserved18};
        for(auto feature:features){
            NVSDK_NGX_FeatureRequirement out={};
            query.FeatureID=feature;
            auto r=NVSDK_NGX_D3D11_GetFeatureRequirements(adapter,&query,&out);
            printf("query id=%d result=%08x",int(feature),unsigned(r));
            if(r==NVSDK_NGX_Result_Success)printf(" flags=%08x",unsigned(out.FeatureSupported));
            puts("");fflush(stdout);
        }
        adapter->Release();dx->Release();c->Release();d->Release();return 0;
    }
    NX("Init",NVSDK_NGX_D3D11_Init_with_ProjectID("0758a10f-9265-4185-8f72-4643a7d226e0",NVSDK_NGX_ENGINE_TYPE_CUSTOM,"1.0",temp,d));
    NVSDK_NGX_Parameter* params=nullptr;
    NX("Capabilities",NVSDK_NGX_D3D11_GetCapabilityParameters(&params));
    int available=0;
    NX("GetAvailable",params->Get(NVSDK_NGX_Parameter_SuperSampling_Available,&available));
    printf("SuperSampling.Available=%d\n",available);
    if(!available) return 4;
    NVSDK_NGX_Handle *h=nullptr;
    // Diagnostic only, never redirect an unsupported feature to SR.
    // Run this only on the standalone DXMT test device, not in a client.
    if(argc==2 && !strcmp(argv[1],"--dxmt-dispatch")){
        char env[32]={};
        if(!GetEnvironmentVariableA("CX_GRAPHICS_BACKEND",env,sizeof(env)) || strcmp(env,"dxmt"))return 8;
        auto nr=NVSDK_NGX_D3D11_CreateFeature(c,NVSDK_NGX_Feature_Reserved18,params,&h);
        printf("Create feature=18 result=%08x handle=%d\n",unsigned(nr),h!=nullptr);
        if(h)NVSDK_NGX_D3D11_ReleaseFeature(h);
        NVSDK_NGX_D3D11_DestroyParameters(params);
        NVSDK_NGX_D3D11_Shutdown1(d);c->Release();d->Release();
        return NVSDK_NGX_FAILED(nr)?4:0;
    }
    NVSDK_NGX_DLSS_Create_Params desc={};
    desc.Feature.InWidth=1280;desc.Feature.InHeight=720;
    desc.Feature.InTargetWidth=1920;desc.Feature.InTargetHeight=1080;
    desc.Feature.InPerfQualityValue=NVSDK_NGX_PerfQuality_Value_MaxQuality;
    desc.InFeatureCreateFlags=NVSDK_NGX_DLSS_Feature_Flags_MVLowRes;
    NX("Create",NGX_D3D11_CREATE_DLSS_EXT(c,&h,params,&desc));
    auto tex=[&](DXGI_FORMAT f,float r,float g,bool output=false){
        D3D11_TEXTURE2D_DESC t={};
        t.Width=output?1920:1280;t.Height=output?1080:720;t.MipLevels=t.ArraySize=t.SampleDesc.Count=1;
        t.Format=f;t.BindFlags=D3D11_BIND_SHADER_RESOURCE|D3D11_BIND_RENDER_TARGET|(output?D3D11_BIND_UNORDERED_ACCESS:0);
        ID3D11Texture2D* a=nullptr;ID3D11RenderTargetView* v=nullptr;
        if(FAILED(d->CreateTexture2D(&t,nullptr,&a))||FAILED(d->CreateRenderTargetView(a,nullptr,&v))) exit(5);
        float clear[]={r,g,0,1};c->ClearRenderTargetView(v,clear);v->Release();return a;
    };
    NVSDK_NGX_D3D11_DLSS_Eval_Params e={};
    e.pInDepth=tex(DXGI_FORMAT_R32_FLOAT,0.5,0);
    e.pInMotionVectors=tex(DXGI_FORMAT_R16G16_FLOAT,0,0);
    e.InMVScaleX=e.InMVScaleY=1;e.InReset=1;e.InRenderSubrectDimensions={1280,720};
    for(int i=0;i<2;i++){
        auto out=tex(DXGI_FORMAT_R8G8B8A8_UNORM,0,0,true);
        e.Feature.pInColor=tex(DXGI_FORMAT_R8G8B8A8_UNORM,1.f-i,(float)i);
        e.Feature.pInOutput=out;
        NX("Evaluate",NGX_D3D11_EVALUATE_DLSS_EXT(c,h,params,&e));
        D3D11_TEXTURE2D_DESC s;out->GetDesc(&s);s.BindFlags=0;s.Usage=D3D11_USAGE_STAGING;s.CPUAccessFlags=D3D11_CPU_ACCESS_READ;
        ID3D11Texture2D* read=nullptr;
        if(FAILED(d->CreateTexture2D(&s,nullptr,&read)))return 6;
        c->CopyResource(read,out);D3D11_MAPPED_SUBRESOURCE map;
        if(FAILED(c->Map(read,0,D3D11_MAP_READ,0,&map)))return 7;
        auto p=(unsigned char*)map.pData+540*map.RowPitch+960*4;
        printf("center RGB %u %u %u\n",p[0],p[1],p[2]);
        if(p[i]<140||p[1-i]>90)return 8;
        c->Unmap(read,0);read->Release();out->Release();e.Feature.pInColor->Release();
    }
    e.pInDepth->Release();e.pInMotionVectors->Release();
    NVSDK_NGX_D3D11_ReleaseFeature(h);NVSDK_NGX_D3D11_DestroyParameters(params);
    NVSDK_NGX_D3D11_Shutdown1(d);c->Release();d->Release();puts("PASS NGX-SR 1280x720 -> 1920x1080");
}
