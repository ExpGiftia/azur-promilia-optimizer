import SwiftUI
import AppKit

struct JPLaunch {
    let cx: String, bottle: String, xxmi: String, backend: String
    var graphics:String?=nil
    static let managerName = "XXMI Launcher.exe"
    static let jpName = "AZUPRO_JP_Gamelauncher.exe"
    static var managerBottle:String {
        let name = UserDefaults.standard.string(forKey:"JP.external.xxBottle") ?? "Promilia-XXMI-GUI"
        let safe = name.range(of:"^Promilia-XXMI-[a-zA-Z0-9]+$",options:.regularExpression) != nil
        return bottles.appendingPathComponent(safe ? name : "Promilia-XXMI-GUI").path
    }
    var wine:String {cx+"/Contents/SharedSupport/CrossOver/bin/wine"}
    var gameRoot:String {
        let base = bottle+"/drive_c"
        return fm.fileExists(atPath:base+"/YostarGames/AZUPRO_JP/AzurPromiliaJP.exe") ? base+"/YostarGames" : base
    }
    var launcher:String {gameRoot+"/AZUPRO_JP_Gamelauncher/"+Self.jpName}
    static func command(_ args:[String]) -> String {
        let p=Process(), out=Pipe()
        p.executableURL=URL(fileURLWithPath:"/bin/ps"); p.arguments=args
        p.standardOutput=out; p.standardError=FileHandle.nullDevice
        do {try p.run()} catch {return ""}
        let s=String(decoding:out.fileHandleForReading.readDataToEndOfFile(),as:UTF8.self)
        p.waitUntilExit()
        return s.trimmingCharacters(in:.whitespacesAndNewlines)
    }
    static func isJP(_ pid:pid_t)->Bool {source(pid) != nil}
    static func source(_ pid:pid_t)->String? {
        let s=command(["-ww","-p",String(pid),"-o","comm="]).replacingOccurrences(of:"\\",with:"/")
        if s.hasSuffix("/AZUPRO_JP/AzurPromiliaJP.exe") {return "game"}
        if s.hasSuffix("/AZUPRO_JP_Gamelauncher/"+jpName) {return "launcher"}
        return nil
    }
    func isRunning(_ paths:String, _ program:String) ->Bool {
        paths.split(separator:"\n").contains { $0.contains("/winewrapper.exe ") && ($0.hasSuffix(" "+program) || $0.contains(" "+program+" ")) }
    }
    func validate() throws {
        guard ["d3dmetal","dxmt"].contains(backend), fm.isExecutableFile(atPath:wine) else {throw JPError("请先选择有效的 CrossOver.app")}
        func regular(_ path:String)->Bool {
            let u=URL(fileURLWithPath:path)
            return path.hasPrefix("/") && (try? u.resourceValues(forKeys:[.isRegularFileKey]).isRegularFile)==true && fm.isReadableFile(atPath:path)
        }
        guard regular(bottle+"/cxbottle.conf"),regular(launcher),regular(gameRoot+"/AZUPRO_JP/AzurPromiliaJP.exe") else {
            throw JPError("请选择包含日服游戏和 Yostar 官方启动器的 CrossOver 容器")
        }
        guard xxmi.hasSuffix("/Resources/Bin/"+Self.managerName),regular(xxmi) else {throw JPError("请选择便携版 Resources/Bin/XXMI Launcher.exe")}
        let target=URL(fileURLWithPath:xxmi).resolvingSymlinksInPath().path
        let base=URL(fileURLWithPath:bottle).resolvingSymlinksInPath().path
        guard !target.lowercased().hasPrefix(base.lowercased()+"/"), base != URL(fileURLWithPath:Self.managerBottle).resolvingSymlinksInPath().path else {throw JPError("请将 XXMI 放在日服容器外")}
        let cfg=URL(fileURLWithPath:xxmi).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("XXMI Launcher Config.json")
        if fm.fileExists(atPath:cfg.path) {
            let obj=try JSONSerialization.jsonObject(with:Data(contentsOf:cfg))
            func interrupted(_ value:Any)->Bool {
                guard let d=value as? [String:Any] else {return false}
                return (d["nogui_context"] as? [String:Any])?["interrupted"] as? Bool == true || d.values.contains(where:interrupted)
            }
            if interrupted(obj) {throw JPError("XXMI 有未完成的自动启动任务。请另选干净的便携包。")}
        }
    }
    func start(_ exe:String,_ args:[String],wait:Bool=false) throws {
        let p=Process()
        p.executableURL=URL(fileURLWithPath:exe); p.arguments=args
        p.standardInput=FileHandle.nullDevice
        p.standardOutput=FileHandle.nullDevice; p.standardError=FileHandle.nullDevice
        p.environment=["HOME":home.path,"USER":NSUserName(),"PATH":"/usr/bin:/bin:/usr/sbin:/sbin","TMPDIR":NSTemporaryDirectory(),"LC_ALL":"en_US.UTF-8"]
        try p.run()
        if wait {
            for _ in 0..<600 {
                if !p.isRunning {break}
                Thread.sleep(forTimeInterval:0.2)
            }
            guard !p.isRunning else {throw JPError("容器创建尚未完成，请稍后检查")}
            guard p.terminationStatus==0 else {throw JPError("无法创建独立的 XXMI 容器")}
        }
    }
    func run(checkOnly:Bool=false) throws -> String {
        try validate()
        let list=Self.command(["-Aww","-o","args="])
        guard !list.isEmpty else { throw JPError("无法核对已运行的进程") }
        let jpRunning=isRunning(list,launcher) || list.contains("AZUPRO_JP\\AzurPromiliaJP.exe")
        let xxRunning=isRunning(list,xxmi)
        if checkOnly {return "日服和 XXMI 路径已验证 · "+backend+" · "+(jpRunning ? "日服进程已开":"日服待启动")+" · "+(xxRunning ? "XXMI 已开":"XXMI 待启动")}
        if graphics != nil {
            if jpRunning {
                throw JPError("日服已运行。要切换超分或后端，请先正常退出游戏及启动器。")
            }
            if list.contains("AZUPRO_JP_Gamelauncher.exe") {
                throw JPError("请正常退出其他日服启动器，再启动隔离副本。")
            }
        }
        if !xxRunning {
            let bx=Self.managerBottle
            if fm.fileExists(atPath:bx), try URL(fileURLWithPath:bx).resourceValues(forKeys:[.isSymbolicLinkKey]).isSymbolicLink == true {throw JPError("不能使用链接作为 XXMI 容器")}
            if !fm.fileExists(atPath:bx) {
                try start((wine as NSString).deletingLastPathComponent+"/cxbottle",["--bottle",bx,"--create","--template","win11_64"],wait:true)
            }
            guard fm.fileExists(atPath:bx+"/cxbottle.conf") else {throw JPError("XXMI 独立容器不完整")}
            try start(wine,["--bottle",bx,"--env","PYGLET_SHADOW_WINDOW=false","--workdir",(xxmi as NSString).deletingLastPathComponent,"--wait-children","--",xxmi,"--"])
        }
        if !jpRunning {
            try start(wine,["--bottle",bottle,"--env",graphics ?? ("CX_GRAPHICS_BACKEND="+backend),"--workdir",(launcher as NSString).deletingLastPathComponent,"--wait-children","--",launcher,"--disable-gpu"])
        }
        Thread.sleep(forTimeInterval:2)
        let after=Self.command(["-Aww","-o","args="])
        guard isRunning(after,xxmi) else {throw JPError("未检测到 XXMI 进程，请检查便携包和 CrossOver")}
        guard isRunning(after,launcher) || after.contains("AZUPRO_JP\\AzurPromiliaJP.exe") else {throw JPError("未检测到日服启动器，请检查容器")}
        return (jpRunning ? "已复用日服进程" : "已启动日服启动器")+" · "+(xxRunning ? "已复用 XXMI 进程" : "已启动 XXMI 进程")+"。请在官方窗口选择开始游戏。"
    }
}

@MainActor final class FXState:ObservableObject {
    @Published var message="仅打开两个独立程序。请在 Yostar 官方窗口内开始游戏。"
    @Published var working=false
    var preview:NSObject?
    var autoPicked=false
    func show(){
        if #available(macOS 15.2,*) {
            let p=preview as? Preview ?? Preview()
            preview=p
            p.status={ [weak self] s in if self?.message != s {self?.message=s} }
            p.pick()
        } else {message="选择单个日服窗口需要 macOS 15.2 或更高版本"}
    }
    func perform(_ op:@escaping () throws -> String){
        guard !working else {return}
        working=true; message="正在检查…"
        DispatchQueue.global(qos:.userInitiated).async {
            let result:String
            do {result=try op()} catch {result=error.localizedDescription}
            DispatchQueue.main.async { self.working=false; self.message=result }
        }
    }
}

struct ExternalPanel:View {
    @ObservedObject var m:Model
    @ObservedObject var fx:FXState
    @AppStorage("JP.fx.sync") var sync=true
    @AppStorage("JP.fx.high") var high=true
    @AppStorage("JP.fx.native") var native=true
    @AppStorage("JP.external.bottle") var jp=""
    @AppStorage("JP.external.manager") var xx=""
    @AppStorage("JP.external.backend") var backend="dxmt"
    private func path(_ title:String,_ value:Binding<String>,_ directory:Bool)->some View{
        HStack {
            Text(title).frame(width:95,alignment:.leading)
            Text(value.wrappedValue.isEmpty ? "尚未选择" : (value.wrappedValue as NSString).lastPathComponent)
                .lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary).help(value.wrappedValue)
            Spacer()
            Button("选择…"){
                let p=NSOpenPanel(); p.canChooseDirectories=directory; p.canChooseFiles = !directory
                if p.runModal() == .OK, let url=p.url {value.wrappedValue=url.path}
            }
        }
    }
    var body:some View{
        let plan=JPLaunch(cx:m.runtime(for:backend),bottle:jp,xxmi:xx,backend:backend)
        let profile=JPProfile(source:plan,sync:sync,high:high,native:native)
        VStack(alignment:.leading,spacing:12) {
            HStack(spacing:14) {
                Image(nsImage:NSApplication.shared.applicationIconImage).resizable().frame(width:58,height:58)
                VStack(alignment:.leading){Text("蓝色星原 · 日服").font(.title.bold());Text("Yostar  /  CrossOver  /  Apple Silicon").foregroundStyle(.secondary)}
                Spacer()
                Text("JP ONLY").font(.caption.bold()).foregroundStyle(.blue)
            }
            GroupBox {
                VStack(spacing:12) {
                    HStack {
                        Text("CrossOver").frame(width:95,alignment:.leading)
                        Text(plan.cx.isEmpty ? "未找到 CrossOver.app" : (plan.cx as NSString).lastPathComponent)
                            .foregroundStyle(.secondary).help(plan.cx)
                        Spacer()
                        Button("选择…"){m.api=Backend(rawValue:backend) ?? .d3dmetal; m.choose(true)}
                    }
                    Divider()
                    path("日服容器",$jp,true);Divider()
                    path("XXMI 管理器",$xx,false);Divider()
                    Picker("图形后端",selection:$backend){ Text("DXMT").tag("dxmt");Text("D3DMetal").tag("d3dmetal") }.pickerStyle(.segmented)
                    Picker("超分路线",selection:$native){
                        Text("CrossOver DLSS").tag(true)
                        Text("XXMI 联动 · 外部 MetalFX").tag(false)
                    }.pickerStyle(.segmented)
                    HStack {
                        Toggle("MSync",isOn:$sync)
                        Spacer()
                        Toggle("高分辨率模式 · 192 DPI",isOn:$high)
                    }.toggleStyle(.switch)
                }.padding(10)
            }
            Text(native ? "游戏内 DLSS 超分 → MetalFX。在画质设置中启用 DLSS。此路线不含 DLSS 5 神经渲染。XXMI 仅打开管理界面。" : "此路线关闭游戏内 DLSS 转接。XXMI 独立运行，MetalFX 放大所选日服窗口。未安装 ReShade 或 Nexus。")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            HStack {
                Button("一键部署"){fx.perform {try profile.deploy()}}
                Button("启动日服和 XXMI"){fx.perform {try profile.launch()} }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                Button("检查路径"){fx.perform {try plan.run(checkOnly:true)}}
                Spacer()
                if fx.working {ProgressView().controlSize(.small)}
            }.controlSize(.large)
            Text("首次部署在原容器旁建 APFS 副本。更改 MSync 或 DPI 会建另一份副本。切换路线请先退出日服和启动器。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            Divider()
            HStack {
                Button("选择日服窗口 · 1.5×"){fx.show()}.disabled(native)
                Button("GPU 自检"){fx.perform { try Spatial.test() }}
                Spacer()
                Button("查看部署目录"){NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath:profile.destination)])}.disabled(!fm.fileExists(atPath:profile.destination))
            }
            Text(fx.message).font(.callout).textSelection(.enabled).frame(maxWidth:.infinity,minHeight:44,alignment:.leading).padding(.horizontal,12).background(Color.secondary.opacity(0.08),in:RoundedRectangle(cornerRadius:10))
        }.disabled(fx.working || m.busy).padding(24).frame(width:590)
        .onAppear {
            if !native, CommandLine.arguments.contains("--measure-jp"), !fx.autoPicked {
                fx.autoPicked=true
                DispatchQueue.main.asyncAfter(deadline:.now()+0.8) {fx.show()}
            }
        }
    }
}

struct IntroPanel:View {
    let enter:()->Void
    private func row(_ icon:String,_ title:String,_ detail:String)->some View {
        HStack(alignment:.top,spacing:13) {
            Image(systemName:icon).font(.title2).foregroundStyle(.blue).frame(width:28)
            VStack(alignment:.leading,spacing:4) {
                Text(title).font(.headline)
                Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            }.frame(maxWidth:.infinity,alignment:.leading)
        }
    }
    var body:some View {
        VStack(alignment:.leading,spacing:16) {
            HStack {
                Image(nsImage:NSApplication.shared.applicationIconImage).resizable().frame(width:54,height:54)
                VStack(alignment:.leading) {
                    Text("蓝色星原 · 日服").font(.title.bold())
                    Text("CrossOver 26 · Apple Silicon · 1.1.0").foregroundStyle(.secondary)
                }
            }
            Text("第一步   选择图形后端").font(.headline)
            row("cpu","D3DMetal 或 DXMT","日服使用 Direct3D 11 时先试 DXMT。若游戏需要 Direct3D 12，请选择 D3DMetal。两个后端都能选下面任一条超分路线。")
            Text("第二步   选择超分路线").font(.headline)
            VStack(alignment:.leading,spacing:12) {
                row("gamecontroller","CrossOver DLSS · 游戏内","让 CrossOver 用 MetalFX 处理游戏的 DLSS 超分请求。游戏内需打开 DLSS。此功能不含 DLSS 5 神经渲染或帧生成。")
                Divider()
                row("macwindow","XXMI 联动 · 外部 MetalFX","XXMI 只打开管理界面。进入游戏后选择日服窗口，独立预览放大 1.5 倍的画面。此路线不调用 DLSS，也不提升游戏自身帧率。")
            }.padding(14).background(Color(nsColor:.controlBackgroundColor),in:RoundedRectangle(cornerRadius:12))
            row("info.circle","DLSS 5 神经渲染 · 仅 Windows 教程说明","DXMT 已实测普通超分。DLSS 5 所需的 Feature 18 未实现。Windows 视频教程仅在 Windows 版提供。")
            Text("选择原始日服容器和 XXMI 便携版后，一键部署两条路线。MSync 控制同步，高分辨率模式向应用报告 192 DPI。原版工具单独保留。").font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            HStack {
                Text("日服专用 · Mac 1.1.0").foregroundStyle(.secondary)
                Link("CrossOver 设置说明",destination:URL(string:"https://support.codeweavers.com/advanced-settings-in-crossover-mac-26")!)
                Spacer()
                Button("进入日服部署",action:enter).buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.defaultAction)
            }
        }.padding(24).frame(width:590)
    }
}

struct ResultsPanel:View {
    var body:some View {
        VStack(alignment:.leading,spacing:16) {
            Text("兼容性记录").font(.title.bold())
            Text("Apple M4  ·  macOS 27.2.1  ·  CrossOver 26.3").foregroundStyle(.secondary)
            GroupBox {
                Grid(alignment:.leading,horizontalSpacing:22,verticalSpacing:12) {
                    GridRow {Text("独立测试").bold();Text("D3DMetal").bold();Text("DXMT").bold()}
                    Divider()
                    GridRow {Text("D3D11 纹理读回");Text("通过");Text("通过")}
                    GridRow {Text("DLSS 超分 · 720p → 1080p");Text("通过");Text("通过")}
                    GridRow {Text("外部 MetalFX · 合成图");Text("通过");Text("通过")}
                    GridRow {Text("DLSS 5 NR · Feature 18");Text("查询失败");Text("不支持")}
                    GridRow {Text("D3D12 设备");Text("可创建");Text("不可用")}
                }.padding(14)
            }
            Text("DXMT · feature 18 not handled · 0bad0000").font(.system(.callout,design:.monospaced)).textSelection(.enabled)
            Text("这些结果来自独立图形程序。未确认日服游戏内的 DLSS 菜单、登录、进服、帧率或真实游戏预览。").fixedSize(horizontal:false,vertical:true)
            Divider()
            Text("如何验证自己的画面").font(.headline)
            Text("选择游戏内路线后，在游戏画质设置中选择 DLSS。若没有此选项，先使用游戏自带的抗锯齿或超分，或改用外部预览。").fixedSize(horizontal:false,vertical:true)
            Text("外部路线请先打开游戏，再选择日服游戏窗口。预览帧率只统计窗口呈现，不能代表游戏引擎帧率。").fixedSize(horizontal:false,vertical:true)
            Link("查看 CrossOver 官方说明",destination:URL(string:"https://support.codeweavers.com/advanced-settings-in-crossover-mac-26")!)
        }.padding(24).frame(width:590)
    }
}
