import SwiftUI
import AppKit

struct JPLaunch {
    let cx: String, bottle: String, xxmi: String, backend: String
    var graphics:String?=nil
    var monitor:String?=nil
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
        guard ["d3dmetal","dxmt"].contains(backend), fm.isExecutableFile(atPath:wine) else {throw JPError(L(.chooseRuntime))}
        func regular(_ path:String)->Bool {
            let u=URL(fileURLWithPath:path)
            return path.hasPrefix("/") && (try? u.resourceValues(forKeys:[.isRegularFileKey]).isRegularFile)==true && fm.isReadableFile(atPath:path)
        }
        guard regular(bottle+"/cxbottle.conf"),regular(launcher),regular(gameRoot+"/AZUPRO_JP/AzurPromiliaJP.exe") else {
            throw JPError(L(.chooseBottle))
        }
        guard xxmi.hasSuffix("/Resources/Bin/"+Self.managerName),regular(xxmi) else {throw JPError(L(.chooseManager))}
        let target=URL(fileURLWithPath:xxmi).resolvingSymlinksInPath().path
        let base=URL(fileURLWithPath:bottle).resolvingSymlinksInPath().path
        guard !target.lowercased().hasPrefix(base.lowercased()+"/"), base != URL(fileURLWithPath:Self.managerBottle).resolvingSymlinksInPath().path else {throw JPError(L(.managerOutside))}
        let cfg=URL(fileURLWithPath:xxmi).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("XXMI Launcher Config.json")
        if fm.fileExists(atPath:cfg.path) {
            let obj=try JSONSerialization.jsonObject(with:Data(contentsOf:cfg))
            func interrupted(_ value:Any)->Bool {
                guard let d=value as? [String:Any] else {return false}
                return (d["nogui_context"] as? [String:Any])?["interrupted"] as? Bool == true || d.values.contains(where:interrupted)
            }
            if interrupted(obj) {throw JPError(L(.managerPending))}
        }
    }
    func start(_ exe:String,_ args:[String],wait:Bool=false) throws {
        if exe=="/usr/bin/python3" {try ReleaseCheck.requireValid()}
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
            guard !p.isRunning else {throw JPError(L(.creating))}
            guard p.terminationStatus==0 else {throw JPError(L(.managerCreate))}
        }
    }
    func run(checkOnly:Bool=false) throws -> String {
        try validate()
        let list=Self.command(["-Aww","-o","args="])
        guard !list.isEmpty else { throw JPError(L(.processCheck)) }
        let jpRunning=isRunning(list,launcher) || list.contains("AZUPRO_JP\\AzurPromiliaJP.exe")
        let xxRunning=isRunning(list,xxmi)
        if checkOnly {return L(.pathsOK)+"\n"+(backend=="dxmt" ? "DXMT":"D3DMetal")+" · "+(jpRunning ? L(.jpOpen):L(.jpIdle))+" · "+(xxRunning ? L(.managerOpen):L(.managerIdle))}
        if graphics != nil {
            if jpRunning {
                throw JPError(L(.quitJP))
            }
            if list.contains("AZUPRO_JP_Gamelauncher.exe") {
                throw JPError(L(.quitOther))
            }
        }
        if !xxRunning {
            let bx=Self.managerBottle
            if fm.fileExists(atPath:bx), try URL(fileURLWithPath:bx).resourceValues(forKeys:[.isSymbolicLinkKey]).isSymbolicLink == true {throw JPError(L(.linkedManager))}
            if !fm.fileExists(atPath:bx) {
                try start((wine as NSString).deletingLastPathComponent+"/cxbottle",["--bottle",bx,"--create","--template","win11_64"],wait:true)
            }
            guard fm.fileExists(atPath:bx+"/cxbottle.conf") else {throw JPError(L(.managerIncomplete))}
            try start(wine,["--bottle",bx,"--env","PYGLET_SHADOW_WINDOW=false","--workdir",(xxmi as NSString).deletingLastPathComponent,"--wait-children","--",xxmi,"--"])
        }
        if !jpRunning {
            let args=["--bottle",bottle,"--env",graphics ?? ("CX_GRAPHICS_BACKEND="+backend),"--workdir",(launcher as NSString).deletingLastPathComponent,"--wait-children","--",launcher,"--disable-gpu"]
            if let monitor {
                guard let file=Bundle.main.path(forResource:"jp_metrics",ofType:"py") else {throw JPError(L(.measureError))}
                try start("/usr/bin/python3",["-EsB",file,"run",bottle,monitor,wine]+args)
            } else {try start(wine,args)}
        }
        Thread.sleep(forTimeInterval:2)
        let after=Self.command(["-Aww","-o","args="])
        guard isRunning(after,xxmi) else {throw JPError(L(.missingManagerProcess))}
        guard isRunning(after,launcher) || after.contains("AZUPRO_JP\\AzurPromiliaJP.exe") else {throw JPError(L(.missingJPProcess))}
        return (jpRunning ? L(.jpReused) : L(.jpStarted))+" · "+(xxRunning ? L(.managerReused) : L(.managerStarted))+L(.startGame)
    }
}

@MainActor final class FXState:ObservableObject {
    @Published var message=L(.independent)
    @Published var working=false
    var preview:NSObject?
    var autoPicked=false
    func show(){
        if #available(macOS 15.2,*) {
            let p=preview as? Preview ?? Preview()
            preview=p
            p.status={ [weak self] s in if self?.message != s {self?.message=s} }
            p.pick()
        } else {message=L(.captureOS)}
    }
    func perform(_ op:@escaping () throws -> String){
        guard !working else {return}
        working=true; message=L(.checking)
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
    @AppStorage("JP.fx.wineMode") var fixMode=0
    @AppStorage("JP.fx.measure") var measure=false
    @AppStorage("JP.external.bottle") var jp=""
    @AppStorage("JP.external.manager") var xx=""
    @AppStorage("JP.external.backend") var backend="dxmt"
    private func path(_ title:String,_ value:Binding<String>,_ directory:Bool)->some View{
        HStack {
            Text(title).frame(width:115,alignment:.leading)
            Text(value.wrappedValue.isEmpty ? L(.unselected) : (value.wrappedValue as NSString).lastPathComponent)
                .lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary).help(value.wrappedValue)
            Spacer()
            Button(L(.browse)){
                let p=NSOpenPanel(); p.canChooseDirectories=directory; p.canChooseFiles = !directory
                if p.runModal() == .OK, let url=p.url {value.wrappedValue=url.path}
            }
        }
    }
    var body:some View{
        let selected=fixMode==0 ? backend:"dxmt"
        let plan=JPLaunch(cx:m.runtime(for:selected),bottle:jp,xxmi:xx,backend:selected)
        let profile=JPProfile(source:plan,sync:sync,high:high,native:native,fixMode:fixMode,measure:measure)
        VStack(alignment:.leading,spacing:8) {
            HStack(spacing:14) {
                Image(nsImage:NSApplication.shared.applicationIconImage).resizable().frame(width:58,height:58)
                VStack(alignment:.leading){Text(L(.jpTitle)).font(.title.bold());Text("Yostar  /  CrossOver  /  ARM64").foregroundStyle(.secondary)}
                Spacer()
                Text(L(.jpTag)).font(.caption.bold()).foregroundStyle(.blue)
            }
            GroupBox {
                VStack(spacing:8) {
                    HStack {
                        Text("CrossOver").frame(width:115,alignment:.leading)
                        Text(plan.cx.isEmpty ? L(.missingRuntime) : (plan.cx as NSString).lastPathComponent)
                            .foregroundStyle(.secondary).help(plan.cx)
                        Spacer()
                        Button(L(.browse)){m.api=Backend(rawValue:selected) ?? .d3dmetal; m.choose(true)}
                    }
                    Divider()
                    path(L(.jpBottle),$jp,true);Divider()
                    path(L(.manager),$xx,false);Divider()
                    Picker("Wine",selection:$fixMode){
                        Text("CrossOver").tag(0)
                        Text(L(.wineReuse)).tag(1)
                        Text(L(.wineClone)).tag(2)
                    }.pickerStyle(.segmented)
                    if fixMode==0 {
                        Picker(L(.backend),selection:$backend){ Text("DXMT").tag("dxmt");Text("D3DMetal").tag("d3dmetal") }.pickerStyle(.segmented)
                    } else {Text(L(.wineNote)).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}
                    if !profile.repaired {
                    Picker(L(.scaling),selection:$native){
                        Text(L(.internalSR)).tag(true)
                        Text(L(.externalSR)).tag(false)
                    }.pickerStyle(.segmented)
                    } else {
                        Label(L(.fixSR),systemImage:"display").font(.callout)
                    }
                    if fixMode != 1 {
                    HStack {
                        Toggle("MSync",isOn:$sync)
                        Spacer()
                        Toggle(L(.highDPI),isOn:$high)
                    }.toggleStyle(.switch)
                    }
                    HStack {
                        Toggle(L(.measure),isOn:$measure).toggleStyle(.switch)
                        Spacer()
                        Button(L(.reports)){
                            do {
                                try fm.createDirectory(at:profile.monitorRoot,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
                                NSWorkspace.shared.open(profile.monitorRoot)
                                fx.message=profile.latestReport()
                            } catch {fx.message=error.localizedDescription}
                        }
                    }
                }.padding(10)
            }
            Text(fixMode==1 ? L(.wineKeep) : (profile.useNative ? L(.bridgeHint,selected == "dxmt" ? "DXMT" : "D3DMetal") : L(.externalHint)))
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            HStack {
                if fixMode != 1 {Button(L(.deploy)){fx.perform {try profile.deploy()}}}
                Button(L(.pair)){fx.perform {try profile.launch()} }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                Button(L(.paths)){fx.perform {try profile.check()}}
                Spacer()
                if fx.working {ProgressView().controlSize(.small)}
            }.controlSize(.large)
            Text(measure ? L(.measureHint) : (fixMode==1 ? L(.wineOKHint):L(.cloneHint))).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            Divider()
            HStack {
                Button(L(.pickWindow)){fx.show()}.disabled(profile.useNative)
                Button(L(.gpuTest)){fx.perform { try Spatial.test().replacingOccurrences(of:" PASS ",with:" "+L(.pass)+" ") }}
                Spacer()
                Button(L(.showCopy)){NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath:profile.destination)])}.disabled(!fm.fileExists(atPath:profile.destination))
            }
            Text(fx.message).font(.callout).lineLimit(4).help(fx.message).textSelection(.enabled).frame(maxWidth:.infinity,minHeight:44,alignment:.leading).padding(.horizontal,12).background(Color.secondary.opacity(0.08),in:RoundedRectangle(cornerRadius:10))
        }.disabled(fx.working || m.busy).padding(24).frame(width:644)
        .onAppear {
            if !profile.useNative, CommandLine.arguments.contains("--measure-jp"), !fx.autoPicked {
                fx.autoPicked=true
                DispatchQueue.main.asyncAfter(deadline:.now()+0.8) {fx.show()}
            }
        }
    }
}

struct IntroPanel:View {
    let enter:()->Void
    @AppStorage("JP.fx.wineMode") var fixMode=0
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
                    Text(L(.jpTitle)).font(.title.bold())
                    Text(L(.hardware)).foregroundStyle(.secondary)
                }
            }
            VStack(alignment:.leading,spacing:8) {
                Text(fixMode==0 ? L(.pipeline):L(.fixSR)).font(.title3.bold())
                Text(fixMode==0 ? L(.flow):L(.wineNote))
                    .font(.callout).fixedSize(horizontal:false,vertical:true)
            }.padding(14).frame(maxWidth:.infinity,alignment:.leading)
                .background(Color.accentColor.opacity(0.09),in:RoundedRectangle(cornerRadius:12))
            row("1.circle",fixMode==0 ? L(.selectDXMT):L(.jpBottle),fixMode==0 ? L(.choosePath):L(.wineOKHint))
            row("2.circle",L(.fromYostar),L(.pairHint))
            row("3.circle",fixMode==0 ? L(.enableDLSS):L(.pickWindow),fixMode==0 ? L(.menuHint):L(.externalHint))
            Divider()
            if fixMode==0 {row("questionmark.circle",L(.missingDLSS),L(.alternatives))}
            Text(L(.windowsGuide))
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            HStack {
                Text(L(.jpOnly)).font(.callout).foregroundStyle(.secondary)
                Link(L(.cxGuide),destination:URL(string:"https://support.codeweavers.com/advanced-settings-in-crossover-mac-26")!)
                Spacer()
                Button(L(.goSetup),action:enter).buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.defaultAction)
            }
        }.padding(24).frame(width:644)
    }
}

struct ResultsPanel:View {
    @AppStorage("JP.fx.wineMode") var fixMode=0
    var body:some View {
        VStack(alignment:.leading,spacing:16) {
            Text(L(.compat)).font(.title.bold())
            Text("Apple M4  ·  macOS 27.2.1  ·  CrossOver 26.3").foregroundStyle(.secondary)
            if fixMode==0 { GroupBox {
                Grid(alignment:.leading,horizontalSpacing:22,verticalSpacing:12) {
                    GridRow {Text(L(.independentTest)).bold();Text("DXMT").bold();Text("D3DMetal").bold()}
                    Divider()
                    GridRow {Text(L(.readback));Text(L(.pass));Text(L(.pass))}
                    GridRow {Text(L(.srTest));Text(L(.pass));Text(L(.pass))}
                    GridRow {Text(L(.externalTest));Text(L(.pass));Text(L(.pass))}
                    GridRow {Text(L(.device));Text(L(.unavailable));Text(L(.available))}
                }.padding(14)
            } }
            Text(L(.limits)).fixedSize(horizontal:false,vertical:true)
            Text(L(.fixSR)).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            Divider()
            Text(L(.testHow)).font(.headline)
            if fixMode==0 {Text(L(.checkSR)).fixedSize(horizontal:false,vertical:true)}
            Text(L(.checkExternal)).fixedSize(horizontal:false,vertical:true)
            Link(L(.cxDocs),destination:URL(string:"https://support.codeweavers.com/advanced-settings-in-crossover-mac-26")!)
        }.padding(24).frame(width:644)
    }
}
