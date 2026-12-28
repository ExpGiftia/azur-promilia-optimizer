import Foundation
import CryptoKit
import Darwin

// All four choices use the same isolated copy of the JP client. Nothing is
// installed into the user's source bottle. Per-session choices go to CrossOver.
struct JPProfile {
    let source:JPLaunch
    let sync, high, native:Bool
    var fixMode:Int=0 // 0 stock, 1 reuse the selected repaired bottle, 2 isolated new profile
    var measure=false
    var repaired:Bool { fixMode != 0 }
    var useNative:Bool { !repaired && native }
    var monitorRoot:URL { home.appendingPathComponent("Library/Application Support/AzurPromiliaJP/Measurements") }
    func latestReport() ->String {
        let contents=(try? fm.contentsOfDirectory(at:monitorRoot,includingPropertiesForKeys:nil)) ?? []
        let reports=contents.filter{UUID(uuidString:$0.lastPathComponent) != nil}
            .map{$0.appendingPathComponent("result.json")}
            .compactMap{u -> (URL,Date)? in
                guard let date=try? u.resourceValues(forKeys:[.contentModificationDateKey]).contentModificationDate else {return nil}
                return (u,date)
            }
        guard let file=reports.max(by:{$0.1<$1.1})?.0,let data=try? Data(contentsOf:file),
              let json=try? JSONSerialization.jsonObject(with:data) as? [String:Any] else {return L(.noFrames)}
        var lines=[L(.noFrames)]
        if let fps=json["game_fps"] as? Double, let p99=json["p99_ms"] as? Double {
            lines=[String(format:"Metal HUD · %.1f FPS · P99 %.2f ms",fps,p99)]
        }
        if let changes=json["previous_exit_to_start"] as? [String:[String:Any]] {
            for group in ["unity","dxmt"] {
                guard let v=changes[group],v["state"] as? String=="compared" else {continue}
                let n={ (name:String) in v[name] as? Int ?? 0 }
                lines.append(L(.cacheDelta,group.uppercased(),n("unchanged"),n("metadata_only"),n("content_changed"),n("removed"),n("added")))
            }
        }
        return lines.joined(separator:"\n")
    }
    var destination:String {
        if fixMode==1 {return source.bottle}
        let base=URL(fileURLWithPath:source.bottle).standardizedFileURL
        let id=SHA256.hash(data:Data(base.path.utf8)).prefix(5).map{String(format:"%02x",$0)}.joined()
        return base.deletingLastPathComponent().appendingPathComponent("PromiliaJP-FX-\(id)-\(sync ? "M":"S")\(high ? "192":"96")"+(repaired ? "-W13":"")).path
    }
    var variables:String {
        let metal=useNative && source.backend=="d3dmetal" ? 1 : 0
        let dxmt=useNative && source.backend=="dxmt" ? 1 : 0
        let settings=fixMode==1 ? "CX_GRAPHICS_BACKEND=dxmt D3DM_ENABLE_METALFX=0 DXMT_ENABLE_NVEXT=0" : "CX_GRAPHICS_BACKEND=\(source.backend) D3DM_ENABLE_METALFX=\(metal) DXMT_ENABLE_NVEXT=\(dxmt) WINEMSYNC=\(sync ? 1:0)"
        return settings+(measure ? " MTL_HUD_ENABLED=1 MTL_HUD_LOG_ENABLED=1":"")
    }
    var route:String {useNative ? L(.bridge) : L(.external)}
    var marker:String {destination+"/.jp-fx-v1"}
    var identity:String {source.bottle+"\n"+String(sync)+"\n"+String(high)+"\n"}
    var plan:JPLaunch {
        var q=JPLaunch(cx:source.cx,bottle:destination,xxmi:source.xxmi,backend:source.backend)
        q.graphics=variables
        return q
    }
    func command(_ exe:String,_ args:[String],_ step:String) throws {
        if exe=="/usr/bin/python3" {try ReleaseCheck.requireValid()}
        let p=Process()
        p.executableURL=URL(fileURLWithPath:exe)
        p.arguments=args
        p.environment=["HOME":home.path,"USER":NSUserName(),"PATH":"/usr/bin:/bin:/usr/sbin:/sbin","TMPDIR":NSTemporaryDirectory(),"LC_ALL":"en_US.UTF-8"]
        p.standardInput=FileHandle.nullDevice
        p.standardOutput=FileHandle.nullDevice
        p.standardError=FileHandle.nullDevice
        try p.run()
        for _ in 0..<1200 {
            if !p.isRunning { break }
            Thread.sleep(forTimeInterval:0.1)
        }
        guard !p.isRunning else { p.terminate(); throw JPError(L(.timeout, step)) }
        guard p.terminationStatus==0 else {throw JPError(L(.exitError, step, p.terminationStatus))}
    }
    func verify() throws {
        try plan.validate()
        if repaired {try fix("compare")}
        let config=try String(contentsOfFile:destination+"/cxbottle.conf",encoding:.utf8)
        let reg=try String(contentsOfFile:destination+"/user.reg",encoding:.utf8)
        let key="\"WINEMSYNC\" = \"\(sync ? 1:0)\""
        guard config.components(separatedBy:.newlines).contains(key) else {throw JPError(L(.syncFail))}
        if high {
            guard reg.contains("\"RetinaMode\"=\"y\""), reg.contains("\"LogPixels\"=dword:000000c0") else {throw JPError(L(.dpiFail))}
        } else if reg.contains("\"RetinaMode\"=\"y\"") {throw JPError(L(.dpiMismatch))}
    }
    func fix(_ action:String) throws {
        guard (1...2).contains(fixMode), source.backend=="dxmt",
              let file=Bundle.main.path(forResource:"jp_wine",ofType:"py") else {throw JPError(L(.wineError))}
        do {
            try command("/usr/bin/python3",["-IB",file,action,source.bottle,source.cx]+(action=="check" ? []:[destination]),"Wine")
        } catch {throw JPError(L(.wineError))}
    }
    func check() throws ->String {
        let status=try source.run(checkOnly:true)
        if repaired {try fix(fixMode==1 ? "check":"preflight")}
        return status+(repaired ? "\n"+L(.wineOK):"")
    }
    func deploy() throws ->String {
        try source.validate()
        if repaired {try fix(fixMode==1 ? "check":"preflight")}
        if fixMode==1 {return L(.wineOK)}
        let base=URL(fileURLWithPath:source.bottle).standardizedFileURL
        guard !base.lastPathComponent.hasPrefix("PromiliaJP-FX-"),
              base.path==base.resolvingSymlinksInPath().path else {throw JPError(L(.original))}
        let root=base.deletingLastPathComponent()
        let lock=open(root.path,O_RDONLY)
        guard lock>=0 else {throw JPError(L(.parent))}
        defer {close(lock)}
        guard flock(lock,LOCK_EX|LOCK_NB)==0 else {throw JPError(L(.locked))}
        let summary="\(source.backend.uppercased()) · \(route) · MSync \(sync ? L(.on):L(.off)) · \(high ? "192":"96") DPI"
        if fm.fileExists(atPath:destination) {
            guard (try? String(contentsOfFile:marker,encoding:.utf8))==identity,
                  URL(fileURLWithPath:destination).resolvingSymlinksInPath().path==destination else {
                throw JPError(L(.foreign))
            }
            try verify()
            return L(.reused)+summary
        }
        guard !JPLaunch.command(["-Aww","-o","comm="]).contains("AzurPromiliaJP.exe") else {throw JPError(L(.quitFirst))}
        let free=try root.resourceValues(forKeys:[.volumeAvailableCapacityKey]).volumeAvailableCapacity ?? 0
        guard free>2_147_483_648 else {throw JPError(L(.space))}
        let exe=(source.wine as NSString).deletingLastPathComponent+"/cxbottle"
        try command(exe,["--bottle",destination,"--create","--template","win11_64","--param","EnvironmentVariables:WINEMSYNC=\(sync ? 1:0)","--param","EnvironmentVariables:CX_GRAPHICS_BACKEND=\(source.backend)"],L(.newBottle))
        guard fm.fileExists(atPath:destination+"/cxbottle.conf") else {throw JPError(L(.noConfig))}
        if repaired {try fix("install")}
        if high {
            for (key,name,type,value) in [("HKCU\\Software\\Wine\\Mac Driver","RetinaMode","REG_SZ","y"),("HKCU\\Control Panel\\Desktop","LogPixels","REG_DWORD","192")] {
                try command(source.wine,["--bottle",destination,"--wait","--","reg.exe","add",key,"/v",name,"/t",type,"/d",value,"/f"],L(.dpiConfig))
            }
        }
        let target=destination+"/drive_c/YostarGames"
        try fm.createDirectory(atPath:target,withIntermediateDirectories:false)
        for folder in ["AZUPRO_JP_Gamelauncher","AZUPRO_JP"] {
            let src=source.gameRoot+"/"+folder, dst=target+"/"+folder
            guard URL(fileURLWithPath:src).resolvingSymlinksInPath().path==src else {throw JPError(L(.unsupportedLink))}
            guard clonefile(src,dst,UInt32(CLONE_NOFOLLOW))==0 else {throw JPError(L(.cloneError, errno))}
        }
        for rel in ["AZUPRO_JP_Gamelauncher/"+JPLaunch.jpName,"AZUPRO_JP/AzurPromiliaJP.exe"] {
            let src=try Data(contentsOf:URL(fileURLWithPath:source.gameRoot+"/"+rel),options:.mappedIfSafe)
            let dst=try Data(contentsOf:URL(fileURLWithPath:target+"/"+rel),options:.mappedIfSafe)
            guard SHA256.hash(data:src)==SHA256.hash(data:dst) else {throw JPError(L(.verifyJP))}
        }
        for _ in 0..<24 {
            if (try? verify()) != nil {break}
            Thread.sleep(forTimeInterval:0.5)
        }
        try verify()
        try Data(identity.utf8).write(to:URL(fileURLWithPath:marker),options:.withoutOverwriting)
        return (repaired ? L(.wineOK)+" · " : L(.deployed))+summary
    }
    func launch() throws -> String {
        _=try deploy()
        var job=plan
        if measure {
            let folder=monitorRoot.appendingPathComponent(UUID().uuidString)
            guard let helper=Bundle.main.path(forResource:"jp_metrics",ofType:"py") else {throw JPError(L(.measureError))}
            let info=source.backend+" "+variables+" "+(fixMode==1 ? "existing":(high ? "192":"96"))+" \(fixMode)"
            try command("/usr/bin/python3",["-EsB",helper,"prepare",destination,folder.path,info],L(.measureError))
            job.monitor=folder.path
        }
        return try job.run()
    }
}
