import Foundation
import CryptoKit
import Darwin

// All four choices use the same isolated copy of the JP client. Nothing is
// installed into the user's source bottle. Per-session choices go to CrossOver.
struct JPProfile {
    let source:JPLaunch
    let sync, high, native:Bool
    var destination:String {
        let base=URL(fileURLWithPath:source.bottle).standardizedFileURL
        let id=SHA256.hash(data:Data(base.path.utf8)).prefix(5).map{String(format:"%02x",$0)}.joined()
        return base.deletingLastPathComponent().appendingPathComponent("PromiliaJP-FX-\(id)-\(sync ? "M":"S")\(high ? "192":"96")").path
    }
    var variables:String {
        let metal=native && source.backend=="d3dmetal" ? 1 : 0
        let dxmt=native && source.backend=="dxmt" ? 1 : 0
        return "CX_GRAPHICS_BACKEND=\(source.backend) D3DM_ENABLE_METALFX=\(metal) DXMT_ENABLE_NVEXT=\(dxmt) WINEMSYNC=\(sync ? 1:0)"
    }
    var route:String {native ? "游戏内 DLSS → MetalFX" : "外部 MetalFX"}
    var marker:String {destination+"/.jp-fx-v1"}
    var identity:String {source.bottle+"\n"+String(sync)+"\n"+String(high)+"\n"}
    var plan:JPLaunch {
        var q=JPLaunch(cx:source.cx,bottle:destination,xxmi:source.xxmi,backend:source.backend)
        q.graphics=variables
        return q
    }
    func command(_ exe:String,_ args:[String],_ step:String) throws {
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
        guard !p.isRunning else { throw JPError("\(step) 超时，请检查隔离容器") }
        guard p.terminationStatus==0 else {throw JPError("\(step) 失败，退出码 \(p.terminationStatus)")}
    }
    func verify() throws {
        try plan.validate()
        let config=try String(contentsOfFile:destination+"/cxbottle.conf",encoding:.utf8)
        let reg=try String(contentsOfFile:destination+"/user.reg",encoding:.utf8)
        let key="\"WINEMSYNC\" = \"\(sync ? 1:0)\""
        guard config.components(separatedBy:.newlines).contains(key) else {throw JPError("MSync 设置校验失败")}
        if high {
            guard reg.contains("\"RetinaMode\"=\"y\""), reg.contains("\"LogPixels\"=dword:000000c0") else {throw JPError("未确认 RetinaMode 和 192 DPI")}
        } else if reg.contains("\"RetinaMode\"=\"y\"") {throw JPError("容器的 RetinaMode 与配置不符")}
    }
    func deploy() throws ->String {
        try source.validate()
        let base=URL(fileURLWithPath:source.bottle).standardizedFileURL
        guard !base.lastPathComponent.hasPrefix("PromiliaJP-FX-"),
              base.path==base.resolvingSymlinksInPath().path else {throw JPError("请选原始日服容器，不要选择联动副本或链接")}
        let root=base.deletingLastPathComponent()
        let lock=open(root.path,O_RDONLY)
        guard lock>=0 else {throw JPError("无法打开日服容器所在目录")}
        defer {close(lock)}
        guard flock(lock,LOCK_EX|LOCK_NB)==0 else {throw JPError("另一个部署任务正在进行")}
        let summary="\(source.backend.uppercased()) · \(route) · MSync \(sync ? "开":"关") · \(high ? "192":"96") DPI"
        if fm.fileExists(atPath:destination) {
            guard (try? String(contentsOfFile:marker,encoding:.utf8))==identity,
                  URL(fileURLWithPath:destination).resolvingSymlinksInPath().path==destination else {
                throw JPError("发现不完整或不属于本工具的同名目录，已停止，未覆盖。")
            }
            try verify()
            return "已复用隔离容器。"+summary
        }
        guard !JPLaunch.command(["-Aww","-o","comm="]).contains("AzurPromiliaJP.exe") else {throw JPError("首次部署前请正常退出日服游戏，并暂停启动器更新")}
        let free=try root.resourceValues(forKeys:[.volumeAvailableCapacityKey]).volumeAvailableCapacity ?? 0
        guard free>2_147_483_648 else {throw JPError("容器所在卷的剩余空间不足 2 GiB")}
        let exe=(source.wine as NSString).deletingLastPathComponent+"/cxbottle"
        try command(exe,["--bottle",destination,"--create","--template","win11_64","--param","EnvironmentVariables:WINEMSYNC=\(sync ? 1:0)","--param","EnvironmentVariables:CX_GRAPHICS_BACKEND=\(source.backend)"],"创建独立容器")
        guard fm.fileExists(atPath:destination+"/cxbottle.conf") else {throw JPError("未找到新容器配置")}
        if high {
            for (key,name,type,value) in [("HKCU\\Software\\Wine\\Mac Driver","RetinaMode","REG_SZ","y"),("HKCU\\Control Panel\\Desktop","LogPixels","REG_DWORD","192")] {
                try command(source.wine,["--bottle",destination,"--wait","--","reg.exe","add",key,"/v",name,"/t",type,"/d",value,"/f"],"高分辨率配置")
            }
        }
        let target=destination+"/drive_c/YostarGames"
        try fm.createDirectory(atPath:target,withIntermediateDirectories:false)
        for folder in ["AZUPRO_JP_Gamelauncher","AZUPRO_JP"] {
            let src=source.gameRoot+"/"+folder, dst=target+"/"+folder
            guard URL(fileURLWithPath:src).resolvingSymlinksInPath().path==src else {throw JPError("不支持链接目录")}
            guard clonefile(src,dst,UInt32(CLONE_NOFOLLOW))==0 else {throw JPError("APFS 克隆失败 \(errno)，未执行完整复制。请检查存储卷和容器。")}
        }
        for rel in ["AZUPRO_JP_Gamelauncher/"+JPLaunch.jpName,"AZUPRO_JP/AzurPromiliaJP.exe"] {
            let src=try Data(contentsOf:URL(fileURLWithPath:source.gameRoot+"/"+rel),options:.mappedIfSafe)
            let dst=try Data(contentsOf:URL(fileURLWithPath:target+"/"+rel),options:.mappedIfSafe)
            guard SHA256.hash(data:src)==SHA256.hash(data:dst) else {throw JPError("日服文件校验失败，请暂停更新后重试")}
        }
        for _ in 0..<24 {
            if (try? verify()) != nil {break}
            Thread.sleep(forTimeInterval:0.5)
        }
        try verify()
        try Data(identity.utf8).write(to:URL(fileURLWithPath:marker),options:.withoutOverwriting)
        return "部署完成，四种组合共用一份日服副本。"+summary
    }
    func launch() throws -> String {
        _=try deploy()
        return try plan.run()
    }
}
