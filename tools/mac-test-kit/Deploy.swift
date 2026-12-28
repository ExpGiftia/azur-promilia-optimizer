import SwiftUI
import AppKit
import UniformTypeIdentifiers

let fm = FileManager.default
let home = fm.homeDirectoryForCurrentUser
let bottles = home.appendingPathComponent("Library/Application Support/CrossOver/Bottles")
let managed = "AzurPromilia-JP-beta.7"
let notes = URL(string:"https://github.com/ExpGiftia/azur-promilia-optimizer/issues")!
enum Backend: String, CaseIterable {
    case dxmt, d3dmetal
    var label: String { self == .dxmt ? "DXMT" : "D3DMetal" }
    var detail: String { self == .dxmt ? L(.defaultDXMT) : L(.compare) }
}

func jpBottles(in root: URL) -> [String] {
    ((try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: [.isSymbolicLinkKey], options: [.skipsHiddenFiles])) ?? []).filter { u in
        guard u.lastPathComponent != managed,
              (try? u.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == false else { return false }
        return ["cxbottle.conf","drive_c/AZUPRO_JP/AzurPromiliaJP.exe","drive_c/AZUPRO_JP_Gamelauncher/AZUPRO_JP_Gamelauncher.exe"].allSatisfy {
            fm.fileExists(atPath:u.appendingPathComponent($0).path)
        }
    }.map(\.lastPathComponent).sorted()
}
func detectedApp() -> String {
    ["/Applications/CrossOver.app",home.appendingPathComponent("Applications/CrossOver.app").path].first {
        fm.isExecutableFile(atPath: $0+"/Contents/SharedSupport/CrossOver/bin/wine")
    } ?? ""
}

@MainActor final class Model: ObservableObject {
    @Published var api: Backend = .dxmt
    @Published var names = jpBottles(in:bottles)
    @Published var selected = ""
    @Published private var runtimes: [String:String] = [:]
    func runtime(for backend:String) -> String { runtimes[backend] ?? detectedApp() }
    var app:String { runtime(for:api.rawValue) }
    init() {
        for backend in Backend.allCases {
            if let path = UserDefaults.standard.string(forKey:"CrossOver."+backend.rawValue),
               fm.isExecutableFile(atPath:path+"/Contents/SharedSupport/CrossOver/bin/wine") {
                runtimes[backend.rawValue] = path
            }
        }
        refresh()
        if !ready && names.count == 1 { selected = names[0] }
    }
    @Published var source = ["YostarGames-JP","YostarGames"].map {home.appendingPathComponent("Downloads/"+$0).path}.first{fm.fileExists(atPath:$0+"/AZUPRO_JP")} ?? ""
    @Published var busy = false
    @Published var ready = false
    @Published var failed = false
    @Published var status = L(.chooseTrusted)
    @Published var log = ""
    @Published var showingLog = false
    @Published var removing = false
    private var task: Process?
    var installed: Bool { selected != "" || ready }

    func refresh() {
        names = jpBottles(in:bottles)
        if !names.contains(selected) { selected = "" }
        ready = (try? String(contentsOf:bottles.appendingPathComponent(managed+"/.ap-jp-kit-2.3.0-beta.7"), encoding:.utf8)) == managed+"\n"
    }
    func choose(_ runtime: Bool) {
        let panel=NSOpenPanel()
        panel.canChooseDirectories = !runtime
        panel.canChooseFiles = runtime
        panel.allowsMultipleSelection=false
        if runtime { panel.allowedContentTypes=[.application] }
        panel.prompt = runtime ? L(.pickCX) : L(.pickSource)
        if panel.runModal() == .OK, let path=panel.url?.path {
            if runtime {
                runtimes[api.rawValue]=path
                UserDefaults.standard.set(path, forKey:"CrossOver."+api.rawValue)
            } else { source=path }
            reset()
        }
    }
    func reset() {
        guard !busy else {return}
        failed=false
        status=L(.changed)
    }
    func run(_ action:String) {
        guard !busy, let helper=Bundle.main.url(forResource:"mac-deploy",withExtension:"command") else {return}
        var args = [helper.path, action,"--backend",api.rawValue]
        if !app.isEmpty {args += ["--app",app]}
        if !selected.isEmpty { args += ["--existing",selected] }
        else if !source.isEmpty { args += ["--source",source] }
        let process=Process(), pipe=Pipe(), input=Pipe()
        process.executableURL=URL(fileURLWithPath:"/usr/bin/perl")
        process.arguments=args
        process.currentDirectoryURL=helper.deletingLastPathComponent()
        process.environment=["HOME":home.path,"PATH":"/usr/bin:/bin:/usr/sbin:/sbin","TMPDIR":NSTemporaryDirectory(),"LC_ALL":"en_US.UTF-8","USER":NSUserName()]
        process.standardInput=input
        process.standardOutput=pipe
        process.standardError=pipe
        let launch=action=="--launch"
        let summary = ["--deploy-only":L(.deployOK),"--launch":L(.ended),"--remove":L(.trashed),"--report":L(.readyReport),"--check":L(.verifiedSetup)]
        log=""
        busy=true; failed=false; task=process
        status=launch ? L(.starting)+api.label+"…" : L(.checkFiles)
        do { try ReleaseCheck.requireValid(); try process.run() } catch {
            status=error.localizedDescription; failed=true;busy=false;task=nil;return
        }
        if action=="--remove" {try? input.fileHandleForWriting.write(contentsOf:Data("MOVE\n".utf8))}
        try? input.fileHandleForWriting.close()
        DispatchQueue.global(qos:.userInitiated).async {
            while true {
                let bytes=pipe.fileHandleForReading.availableData
                if bytes.isEmpty {break}
                let chunk=String(decoding:bytes,as:UTF8.self)
                DispatchQueue.main.async {
                    self.log=String((self.log+chunk).suffix(32000))
                    if chunk.contains("Leave this window") { self.status=L(.active) }
                    else if !launch { self.status=L(.checkFiles) }
                }
            }
            process.waitUntilExit()
            let passed=process.terminationStatus==0
            DispatchQueue.main.async {
                self.task=nil;self.busy=false;self.failed = !passed
                self.refresh()
                self.status=passed ? (summary[action] ?? L(.done)) : L(.failed)
                if action=="--report" || !passed {self.showingLog=true}
            }
        }
    }
}

struct Panel: View {
    @ObservedObject var m: Model
    @Environment(\.colorScheme) private var scheme
    private var accent:Color { scheme == .dark ? Color(red:0.38,green:0.68,blue:1) : Color(red:0.12,green:0.34,blue:0.82) }
    private func location(_ title:String,_ value:String,_ app:Bool) -> some View {
        HStack(spacing:10) {
            Text(title).foregroundStyle(.secondary).frame(width:125,alignment:.leading)
            Text(value.isEmpty ? L(.chooseLocation) : NSString(string:value).abbreviatingWithTildeInPath)
                .truncationMode(.middle).lineLimit(1).help(value)
            Spacer()
            Button(L(.browseLegacy)){ m.choose(app) }
        }
    }
    var body:some View {
        VStack(alignment:.leading,spacing:18) {
            HStack(spacing:14){
                Image(nsImage:NSApplication.shared.applicationIconImage).resizable().frame(width:58,height:58)
                VStack(alignment:.leading,spacing:3){
                    Text(L(.brand)).font(.system(size:25,weight:.bold))
                    Text(L(.jpClient)).foregroundStyle(.secondary)
                }
                Spacer()
                Text(L(.beta)).font(.system(size:10,weight:.bold)).tracking(1)
                    .padding(.horizontal,11).padding(.vertical,6).foregroundStyle(accent).background(accent.opacity(0.11),in:Capsule())
            }
            VStack(alignment:.leading,spacing:12) {
                Text(L(.installation)).font(.headline)
                VStack(spacing:12) {
                    location("CrossOver",m.app,true)
                    Divider()
                    HStack(spacing:10) {
                        Text(L(.bottle)).foregroundStyle(.secondary).frame(width:125,alignment:.leading)
                        Picker(L(.bottle),selection:$m.selected){
                            Text(m.ready ? managed : L(.createBeta)).tag("")
                            ForEach(m.names,id:\.self) {Text($0).tag($0)}
                        }.labelsHidden().frame(maxWidth:.infinity)
                        Button {m.refresh();m.reset()} label:{Image(systemName:"arrow.clockwise")}.help(L(.refresh))
                    }
                    if !m.installed { Divider();location(L(.source),m.source,false) }
                }.padding(15).background(Color(nsColor:.controlBackgroundColor),in:RoundedRectangle(cornerRadius:13))
                Text(m.installed ? L(.reuse) : L(.parentFolder))
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                Text(L(.sessionGraphics)).font(.headline).padding(.top,4)
                HStack(spacing:12){
                    ForEach(Backend.allCases,id:\.rawValue){ item in
                        let on = m.api==item
                        Button {m.api=item} label:{
                            HStack(spacing:10){
                                Image(systemName:on ? "checkmark.circle.fill":"circle").font(.title2).foregroundStyle(on ? accent:Color.secondary)
                                VStack(alignment:.leading,spacing:4){
                                    Text(item.label).font(.system(size:15,weight:.semibold))
                                    Text(item.detail).font(.callout).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }.padding(14).contentShape(Rectangle())
                        }.buttonStyle(.plain).background(on ? accent.opacity(0.08):Color(nsColor:.controlBackgroundColor),in:RoundedRectangle(cornerRadius:12))
                            .overlay(RoundedRectangle(cornerRadius:12).stroke(on ? accent:Color.secondary.opacity(0.26),lineWidth:on ? 1.6:1))
                            .accessibilityValue(on ? "Selected":"")
                    }
                }
                Text(L(.writable)).font(.callout).foregroundStyle(.secondary)
            }.disabled(m.busy)
            HStack(alignment:.center,spacing:10){
                if m.busy {ProgressView().controlSize(.small)}
                else {Image(systemName:m.failed ? "exclamationmark.triangle.fill":"info.circle").foregroundStyle(m.failed ? Color.orange:accent)}
                Text(m.status).lineLimit(2).frame(maxWidth:.infinity,alignment:.leading).help(m.status)
                Button(L(.details)){m.showingLog=true}.disabled(m.log.isEmpty)
            }.frame(minHeight:34)
            Divider()
            HStack {
                Menu(L(.tools)){
                    Button(L(.report)){m.run("--report")}.disabled(m.busy)
                    Button(L(.finder)){NSWorkspace.shared.open(bottles)}
                    Button(L(.feedback)){NSWorkspace.shared.open(notes)}
                    Divider()
                    Button(L(.trashBeta),role:.destructive){m.removing=true}.disabled(m.busy || !m.selected.isEmpty || !m.ready)
                }.fixedSize()
                Spacer()
                Button(L(.check)){m.run("--check")}.disabled(m.busy)
                Button(m.installed ? L(.openLauncher) : L(.deployLegacy)){m.run(m.installed ? "--launch":"--deploy-only")}
                    .buttonStyle(.borderedProminent).tint(Color.blue).keyboardShortcut(.defaultAction)
                    .disabled(m.busy || m.app.isEmpty || (!m.installed && m.source.isEmpty))
            }.controlSize(.large)
        }.padding(24).frame(width:644).background(Color(nsColor:.windowBackgroundColor))
        .onAppear {m.refresh()}
        .onChange(of:m.selected){_ in m.reset()}.onChange(of:m.api){_ in m.reset()}
        .sheet(isPresented:$m.showingLog){
            VStack(alignment:.leading,spacing:14) {
                Text(L(.localDetails)).font(.title2.bold())
                Text(L(.privacy)+" "+L(.originalLog)).font(.callout).foregroundStyle(.secondary)
                ScrollView {Text(m.log).font(.system(.body,design:.monospaced)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)}.padding().background(Color(nsColor:.textBackgroundColor),in:RoundedRectangle(cornerRadius:10))
                HStack {Spacer();Button(L(.done)){m.showingLog=false}.keyboardShortcut(.defaultAction)}
            }.padding(22).frame(width:560,height:360)
        }
        .alert(L(.trashQuestion),isPresented:$m.removing) {
            Button(L(.cancel),role:.cancel){}
            Button(L(.trash),role:.destructive){m.run("--remove")}
        } message:{ Text(L(.trashDetail)) }
    }
}
struct UserGuideView: View {
    @Binding var isOpen: Bool
    private var lines: [String] {
        guard let file=Bundle.main.url(forResource:UILanguage.guide,withExtension:"md"),
              let text=try? String(contentsOf:file,encoding:.utf8) else {return [L(.guideMissing)]}
        return text.components(separatedBy:.newlines).filter{!$0.isEmpty}
    }
    var body: some View {
        let items=lines
        VStack(alignment:.leading,spacing:14) {
            HStack {
                Text(L(.guide)).font(.title2.bold())
                Spacer()
                Button(L(.done)){isOpen=false}.keyboardShortcut(.defaultAction)
            }
            Divider()
            ScrollView {
                VStack(alignment:.leading,spacing:10) {
                    ForEach(items.indices,id:\.self){index in
                        let line=items[index]
                        if line.hasPrefix("# ") {
                            Text(String(line.dropFirst(2))).font(.title3.bold())
                        } else if line.hasPrefix("## ") {
                            Text(String(line.dropFirst(3))).font(.headline).padding(.top,10)
                        } else {
                            let content=(try? AttributedString(markdown:line,options:.init(interpretedSyntax:.inlineOnlyPreservingWhitespace))) ?? AttributedString(line)
                            Text(content).lineSpacing(3).fixedSize(horizontal:false,vertical:true)
                        }
                    }
                }.frame(maxWidth:.infinity,alignment:.leading).textSelection(.enabled).padding(.trailing,12)
            }
        }.padding(22).frame(width:610,height:540)
    }
}

struct JPHome: View {
    @ObservedObject var model:Model
    @ObservedObject var fx:FXState
    @Binding var tab:Int
    @State private var showGuide=false
    @AppStorage("JP.ui.language") var language="auto"

    var body: some View {
        VStack(spacing:0) {
            HStack(spacing:10) {
                Picker(L(.mode),selection:$tab) {
                    Text(L(.intro)).tag(0)
                    Text(L(.setup)).tag(1)
                    Text(L(.results)).tag(2)
                    Text(L(.legacy)).tag(3)
                }.pickerStyle(.segmented).labelsHidden()
                Menu {
                    Picker(L(.language),selection:$language) {
                        Text(L(.auto)).tag("auto")
                        Text("简体中文").tag("zh-Hans")
                        Text("繁體中文").tag("zh-Hant")
                        Text("日本語").tag("ja")
                        Text("English").tag("en")
                    }.pickerStyle(.inline)
                    Divider()
                    Button(L(.guide)) { showGuide=true }
                } label: {
                    Label(L(.language),systemImage:"globe")
                }.fixedSize()
            }.frame(width:596).padding(.top,14).disabled(model.busy || fx.working)
            Group {
                if tab==0 { IntroPanel {tab=1} }
                else if tab==1 { ExternalPanel(m:model,fx:fx) }
                else if tab==2 { ResultsPanel() }
                else { Panel(m:model) }
            }.id(language)
        }
        .environment(\.locale,Locale(identifier:UILanguage.current))
        .sheet(isPresented:$showGuide) { UserGuideView(isOpen:$showGuide) }
        .onChange(of:language){_ in
            if !fx.working { fx.message=L(.independent) }
            if !model.busy { model.failed=false; model.status=L(.chooseTrusted) }
        }
    }
}

@main struct Deployment: App {
    @StateObject var model=Model()
    @StateObject private var fx=FXState()
    @State private var tab=CommandLine.arguments.contains("--measure-jp") ? 1 : 0
    init() {
        let args=CommandLine.arguments
        do { try ReleaseCheck.requireValid() }
        catch {
            let message=L(.badRelease)
            if args.dropFirst().contains(where:{$0.hasPrefix("--")}) {
                FileHandle.standardError.write(Data((message+"\n").utf8))
            } else {
                let alert=NSAlert()
                alert.messageText=message
                alert.alertStyle = .critical
                alert.runModal()
            }
            exit(65)
        }
        if args.contains("--self-check") {
            #if AP_SIGNED_RELEASE
            print("PASS AP-INTL-ES256-V1 2.3.2 14 mac-arm64 jp")
            exit(0)
            #else
            exit(78)
            #endif
        }
        if args.contains("--jp-deploy") || args.contains("--gpu-test") || args.contains("--jp-check") || args.contains("--jp-pair") {
            do {
                if args.contains("--gpu-test") { print(try Spatial.test()) }
                else {
                    let d=UserDefaults.standard
                    let selectedBackend=d.string(forKey:"JP.external.backend") ?? "dxmt"
                    let jp=JPLaunch(cx:d.string(forKey:"CrossOver."+selectedBackend) ?? detectedApp(),bottle:d.string(forKey:"JP.external.bottle") ?? "",xxmi:d.string(forKey:"JP.external.manager") ?? "",backend:d.string(forKey:"JP.external.backend") ?? "dxmt")
                    let profile=JPProfile(source:jp,sync:d.object(forKey:"JP.fx.sync") == nil || d.bool(forKey:"JP.fx.sync"),high:d.object(forKey:"JP.fx.high") == nil || d.bool(forKey:"JP.fx.high"),native:d.object(forKey:"JP.fx.native") == nil || d.bool(forKey:"JP.fx.native"),fixMode:d.integer(forKey:"JP.fx.wineMode"),measure:d.bool(forKey:"JP.fx.measure"))
                    if args.contains("--jp-deploy") {
                        print(try profile.deploy())
                        print("PROFILE="+profile.destination)
                        print("ENV="+profile.variables)
                    } else if args.contains("--jp-check") {print(try profile.check())}
                    else if profile.repaired || profile.measure {print(try profile.launch())}
                    else {print(try jp.run())}
                }
                exit(0)
            } catch { print(error.localizedDescription); exit(1) }
        }
    }
    var body:some Scene {
        Window("Azur Promilia JP",id:"main") {
            JPHome(model:model,fx:fx,tab:$tab)
        }
        .windowResizability(.contentSize)
        .commands {CommandGroup(replacing:.newItem){}}
    }
}
