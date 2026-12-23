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
    var detail: String { self == .dxmt ? "Default · DX11 to Metal" : "Compare · Web login test" }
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
    @Published var status = "Select a trusted installation, then check setup."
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
        panel.prompt = runtime ? "Select CrossOver" : "Choose JP folder"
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
        status="Settings changed. Run Check to validate them."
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
        let summary = ["--deploy-only":"Deployment verified. Open the official launcher when ready.","--launch":"Session ended. You can switch graphics backends.","--remove":"Test bottle moved to Trash.","--report":"Local report ready. Nothing was uploaded.","--check":"Setup check passed. Game login still needs testing."]
        log=""
        busy=true; failed=false; task=process
        status=launch ? "Starting the official launcher with "+api.label+"…" : "Checking CrossOver and game files…"
        do { try process.run() } catch {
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
                    if chunk.contains("Leave this window") { self.status="Session active. Choose Start Game in the official launcher." }
                    else if !launch, let last=chunk.split(separator:"\n").last { self.status=String(last) }
                }
            }
            process.waitUntilExit()
            let passed=process.terminationStatus==0
            DispatchQueue.main.async {
                self.task=nil;self.busy=false;self.failed = !passed
                self.refresh()
                self.status=passed ? (summary[action] ?? "Done") : (self.log.split(separator:"\n").last.map(String.init) ?? "Task failed. Check the local log.")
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
            Text(title).foregroundStyle(.secondary).frame(width:100,alignment:.leading)
            Text(value.isEmpty ? "Choose a location" : NSString(string:value).abbreviatingWithTildeInPath)
                .truncationMode(.middle).lineLimit(1).help(value)
            Spacer()
            Button("Browse…"){ m.choose(app) }
        }
    }
    var body:some View {
        VStack(alignment:.leading,spacing:18) {
            HStack(spacing:14){
                Image(nsImage:NSApplication.shared.applicationIconImage).resizable().frame(width:58,height:58)
                VStack(alignment:.leading,spacing:3){
                    Text("Azur Promilia").font(.system(size:25,weight:.bold))
                    Text("JP client  ·  CrossOver for Apple silicon").foregroundStyle(.secondary)
                }
                Spacer()
                Text("MAC BETA 7").font(.system(size:10,weight:.bold)).tracking(1)
                    .padding(.horizontal,11).padding(.vertical,6).foregroundStyle(accent).background(accent.opacity(0.11),in:Capsule())
            }
            VStack(alignment:.leading,spacing:12) {
                Text("Installation").font(.headline)
                VStack(spacing:12) {
                    location("CrossOver",m.app,true)
                    Divider()
                    HStack(spacing:10) {
                        Text("Bottle").foregroundStyle(.secondary).frame(width:100,alignment:.leading)
                        Picker("Bottle",selection:$m.selected){
                            Text(m.ready ? managed : "Create a new beta.7 bottle").tag("")
                            ForEach(m.names,id:\.self) {Text($0).tag($0)}
                        }.labelsHidden().frame(maxWidth:.infinity)
                        Button {m.refresh();m.reset()} label:{Image(systemName:"arrow.clockwise")}.help("Refresh CrossOver bottles")
                    }
                    if !m.installed { Divider();location("JP source",m.source,false) }
                }.padding(15).background(Color(nsColor:.controlBackgroundColor),in:RoundedRectangle(cornerRadius:13))
                Text(m.installed ? "Uses the selected game and its existing sign-in data. No new copy is made." : "Choose the parent of AZUPRO_JP and AZUPRO_JP_Gamelauncher on local APFS.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                Text("Graphics for this launch").font(.headline).padding(.top,4)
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
                Text("Unity cache stays writable. The selected backend applies to this session only.").font(.callout).foregroundStyle(.secondary)
            }.disabled(m.busy)
            HStack(alignment:.center,spacing:10){
                if m.busy {ProgressView().controlSize(.small)}
                else {Image(systemName:m.failed ? "exclamationmark.triangle.fill":"info.circle").foregroundStyle(m.failed ? Color.orange:accent)}
                Text(m.status).lineLimit(2).frame(maxWidth:.infinity,alignment:.leading).help(m.status)
                Button("Details"){m.showingLog=true}.disabled(m.log.isEmpty)
            }.frame(minHeight:34)
            Divider()
            HStack {
                Menu("Tools"){
                    Button("Local report"){m.run("--report")}.disabled(m.busy)
                    Button("Show bottles in Finder"){NSWorkspace.shared.open(bottles)}
                    Button("Open release and feedback"){NSWorkspace.shared.open(notes)}
                    Divider()
                    Button("Move beta.7 bottle to Trash…",role:.destructive){m.removing=true}.disabled(m.busy || !m.selected.isEmpty || !m.ready)
                }.fixedSize()
                Spacer()
                Button("Check"){m.run("--check")}.disabled(m.busy)
                Button(m.installed ? "Open launcher" : "Deploy bottle"){m.run(m.installed ? "--launch":"--deploy-only")}
                    .buttonStyle(.borderedProminent).tint(Color.blue).keyboardShortcut(.defaultAction)
                    .disabled(m.busy || m.app.isEmpty || (!m.installed && m.source.isEmpty))
            }.controlSize(.large)
        }.padding(24).frame(width:590).background(Color(nsColor:.windowBackgroundColor))
        .onAppear {m.refresh()}
        .onChange(of:m.selected){_ in m.reset()}.onChange(of:m.api){_ in m.reset()}
        .sheet(isPresented:$m.showingLog){
            VStack(alignment:.leading,spacing:14) {
                Text("Local details").font(.title2.bold())
                Text("Review personal paths before sharing. No information is sent automatically.").font(.callout).foregroundStyle(.secondary)
                ScrollView {Text(m.log).font(.system(.body,design:.monospaced)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)}.padding().background(Color(nsColor:.textBackgroundColor),in:RoundedRectangle(cornerRadius:10))
                HStack {Spacer();Button("Done"){m.showingLog=false}.keyboardShortcut(.defaultAction)}
            }.padding(22).frame(width:560,height:360)
        }
        .alert("Move the beta.7 bottle to Trash?",isPresented:$m.removing) {
            Button("Cancel",role:.cancel){}
            Button("Move to Trash",role:.destructive){m.run("--remove")}
        } message:{ Text("This includes the beta.7 game copy, saved sign-in data and shader snapshots. Keep the original game folder.") }
    }
}
@main struct Deployment: App {
    @StateObject var model=Model()
    @StateObject private var fx=FXState()
    @State private var tab=CommandLine.arguments.contains("--measure-jp") ? 1 : 0
    init() {
        let args=CommandLine.arguments
        if args.contains("--jp-deploy") || args.contains("--gpu-test") || args.contains("--jp-check") || args.contains("--jp-pair") {
            do {
                if args.contains("--gpu-test") { print(try Spatial.test()) }
                else {
                    let d=UserDefaults.standard
                    let selectedBackend=d.string(forKey:"JP.external.backend") ?? "dxmt"
                    let jp=JPLaunch(cx:d.string(forKey:"CrossOver."+selectedBackend) ?? detectedApp(),bottle:d.string(forKey:"JP.external.bottle") ?? "",xxmi:d.string(forKey:"JP.external.manager") ?? "",backend:d.string(forKey:"JP.external.backend") ?? "dxmt")
                    let profile=JPProfile(source:jp,sync:d.object(forKey:"JP.fx.sync") == nil || d.bool(forKey:"JP.fx.sync"),high:d.object(forKey:"JP.fx.high") == nil || d.bool(forKey:"JP.fx.high"),native:d.object(forKey:"JP.fx.native") == nil || d.bool(forKey:"JP.fx.native"))
                    if args.contains("--jp-deploy") {
                        print(try profile.deploy())
                        print("PROFILE="+profile.destination)
                        print("ENV="+profile.variables)
                    } else {print(try jp.run(checkOnly:args.contains("--jp-check")))}
                }
                exit(0)
            } catch { print(error.localizedDescription); exit(1) }
        }
    }
    var body:some Scene {
        Window("Azur Promilia JP",id:"main") {
            VStack(spacing:0) {
                Picker("模式",selection:$tab) {
                    Text("启动介绍").tag(0);Text("日服联动").tag(1);Text("验证结果").tag(2);Text("原版工具").tag(3)
                }.pickerStyle(.segmented).labelsHidden().frame(width:440).padding(.top,14).disabled(model.busy || fx.working)
                if tab==0 { IntroPanel {tab=1} } else if tab==1 {ExternalPanel(m:model,fx:fx)} else if tab==2 {ResultsPanel()} else {Panel(m:model)}
            }
        }
        .windowResizability(.contentSize)
        .commands {CommandGroup(replacing:.newItem){}}
    }
}
