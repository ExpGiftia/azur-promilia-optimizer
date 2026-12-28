import AppKit
import ScreenCaptureKit
import MetalFX
import QuartzCore
import CoreMedia
import SwiftUI

struct JPError: LocalizedError {
    let text: String
    init(_ t: String) { text = t }
    var errorDescription: String? { text }
}

// ScreenCaptureKit can coalesce or drop frames. Never merge these intervals with game HUD data.
final class WindowIntervals {
    private var file:FileHandle?
    private var last:[String:Double]=[:]
    private var buffer="source,timestamp_s,interval_ms\n"
    init(folder:URL) throws {
        try fm.createDirectory(at:folder,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        let path=folder.appendingPathComponent("preview-"+UUID().uuidString+".csv")
        guard fm.createFile(atPath:path.path,contents:nil,attributes:[.posixPermissions:0o600]) else {throw JPError(L(.measureError))}
        file=try FileHandle(forWritingTo:path)
    }
    func add(_ source:String,_ timestamp:Double) {
        guard timestamp.isFinite,timestamp>0 else{return}
        if let prior=last[source] {
            guard timestamp>prior else{return}
            buffer+="\(source),\(timestamp),\((timestamp-prior)*1000)\n"
            if buffer.utf8.count>=4096 {flush()}
        }
        last[source]=timestamp
    }
    func flush(){
        try? file?.write(contentsOf:Data(buffer.utf8))
        buffer=""
    }
    deinit {flush();try? file?.close()}
}

// Private textures isolate the scaler from the lifetime and access flags of the capture surface.
final class Spatial {
    let device: MTLDevice, queue: MTLCommandQueue, scaler: MTLFXSpatialScaler
    let input: MTLTexture, output: MTLTexture
    init(width w: Int, height h: Int) throws {
        guard w > 0, h > 0, w <= 4096, h <= 2304,
              let gpu = MTLCreateSystemDefaultDevice(), MTLFXSpatialScalerDescriptor.supportsDevice(gpu),
              let q = gpu.makeCommandQueue() else { throw JPError(L(.windowSize)) }
        device = gpu; queue = q
        let d = MTLFXSpatialScalerDescriptor()
        d.inputWidth = w; d.inputHeight = h
        d.outputWidth = w * 3 / 2; d.outputHeight = h * 3 / 2
        d.colorTextureFormat = .bgra8Unorm; d.outputTextureFormat = .bgra8Unorm
        d.colorProcessingMode = .perceptual
        guard let s = d.makeSpatialScaler(device: gpu) else { throw JPError(L(.scaler)) }
        scaler = s
        func texture(_ w:Int,_ h:Int,_ flags:MTLTextureUsage) throws -> MTLTexture {
            let t = MTLTextureDescriptor.texture2DDescriptor(pixelFormat:.bgra8Unorm,width:w,height:h,mipmapped:false)
            t.storageMode = .private; t.usage = flags
            guard let result = gpu.makeTexture(descriptor:t) else { throw JPError(L(.texture)) }
            return result
        }
        input = try texture(w,h,s.colorTextureUsage.union(.shaderRead))
        output = try texture(d.outputWidth,d.outputHeight,s.outputTextureUsage.union(.shaderRead))
        s.colorTexture = input; s.outputTexture = output
        s.inputContentWidth = w; s.inputContentHeight = h
    }
    func encode(_ buffer:MTLCommandBuffer) { scaler.encode(commandBuffer:buffer) }

    // A sparse probe once per second. Do not store pixels or display contents.
    func sample(_ encoder:MTLBlitCommandEncoder) -> MTLBuffer? {
        guard let buffer=device.makeBuffer(length:32*256,options:.storageModeShared) else {return nil}
        for k in 0..<32 {
            let x=(2*(k%8)+1)*output.width/16, y=(2*(k/8)+1)*output.height/8
            encoder.copy(from:output,sourceSlice:0,sourceLevel:0,sourceOrigin:MTLOrigin(x:x,y:y,z:0),
                         sourceSize:MTLSize(width:1,height:1,depth:1),to:buffer,destinationOffset:256*k,
                         destinationBytesPerRow:256,destinationBytesPerImage:256)
        }
        return buffer
    }
    static func nonblack(_ b:MTLBuffer) -> Int {
        var count=0
        for i in 0..<32 {
            let pixel=b.contents().advanced(by:i*256).assumingMemoryBound(to:UInt8.self)
            if max(pixel[0],pixel[1],pixel[2])>12 {count+=1}
        }
        return count
    }
    static func test() throws -> String {
        let p = try Spatial(width:1280,height:720)
        let bytes = p.output.width * p.output.height * 4
        guard let read = p.device.makeBuffer(length:bytes,options:.storageModeShared) else {throw JPError(L(.buffer))}
        var values = [Int]()
        for color in [0.125,0.875] {
            guard let cmd = p.queue.makeCommandBuffer(), let fill = cmd.makeBlitCommandEncoder(),
                  let source = p.device.makeBuffer(length:1280*720*4,options:.storageModeShared) else {throw JPError(L(.setupGPU))}
            let data = source.contents().bindMemory(to:UInt32.self,capacity:1280*720)
            for y in 0..<720 {
                for x in 0..<1280 {
                    let v = UInt32((x < 640 ? color : 1-color)*255)
                    data[1280*y+x] = 0xff000000 | v*0x010101
                }
            }
            fill.copy(from:source,sourceOffset:0,sourceBytesPerRow:5120,sourceBytesPerImage:5120*720,
                      sourceSize:MTLSize(width:1280,height:720,depth:1),to:p.input,destinationSlice:0,destinationLevel:0,destinationOrigin:MTLOrigin())
            fill.endEncoding()
            p.encode(cmd)
            guard let b = cmd.makeBlitCommandEncoder() else {throw JPError(L(.encoder))}
            b.copy(from:p.output,sourceSlice:0,sourceLevel:0,sourceOrigin:MTLOrigin(),
                   sourceSize:MTLSize(width:1920,height:1080,depth:1),to:read,destinationOffset:0,destinationBytesPerRow:7680,destinationBytesPerImage:bytes)
            guard let probe=p.sample(b) else {throw JPError(L(.sample))}
            b.endEncoding(); cmd.commit(); cmd.waitUntilCompleted()
            guard cmd.status == .completed else {throw cmd.error ?? JPError(L(.command))}
            guard nonblack(probe)==32 else {throw JPError(L(.probe))}
            for x in [480,1440] { values.append(Int(read.contents().load(fromByteOffset:4*(540*1920+x),as:UInt8.self))) }
        }
        guard values[0]<70, values[1]>185, values[2]>185, values[3]<70 else {throw JPError(L(.pixels, values))}
        return "\(p.device.name) MetalFX 1280×720 → 1920×1080 PASS \(values)"
    }
}

@available(macOS 15.2, *)
final class Preview: NSObject, SCContentSharingPickerObserver, SCStreamOutput, SCStreamDelegate, NSWindowDelegate {
    private var stream:SCStream?
    private var panel:NSWindow?
    private let layer = CAMetalLayer()
    private var pipe:Spatial?
    private var cache:CVMetalTextureCache?
    private var framePending = false
    private var generation = 0
    private var timing:WindowIntervals?
    private var observing = false
    private var kind = ""
    private var lastSample = 0.0
    private var completed = 0
    private var seen = 0, presented = 0
    private var previous = (0,0,0)
    private var tick=0.0
    private var meter:Timer?
    private var litCount:Int?
    private func updateMeter() {
        let now=CACurrentMediaTime(), elapsed=now-tick
        guard elapsed>0 else {return}
        let counts=[seen-previous.0,completed-previous.1,presented-previous.2]
        let numbers=counts.map { String(format:"%.1f",Double($0)/elapsed) }
        let label=kind=="game" ? L(.game) : L(.launcher)
        let dark=litCount==0 ? L(.black):""
        status(L(.metrics, label, numbers[0], numbers[1], numbers[2])+dark)
        report("meter source=\(kind) elapsed=\(elapsed) captured=\(counts[0]) processed=\(counts[1]) presented=\(counts[2])")
        previous=(seen,completed,presented);tick=now
    }
    private func report(_ event:String) {
        if CommandLine.arguments.contains("--measure-jp") {
            FileHandle.standardOutput.write(Data(("JPFX "+event+"\n").utf8))
        }
    }
    var status: (String)->Void = {_ in}
    func pick() {
        stop()
        let picker = SCContentSharingPicker.shared
        var config = SCContentSharingPickerConfiguration()
        config.allowedPickerModes = [.singleWindow]
        config.allowsChangingSelectedContent = false
        picker.defaultConfiguration = config
        picker.add(self); observing = true
        picker.isActive = true
        report("picker")
        picker.present(using:.window)
    }
    func stop() {
        timing=nil
        if stream != nil {report("stop source=\(kind) frames=\(completed)")}
        meter?.invalidate();meter=nil
        seen=0;presented=0;previous=(0,0,0);litCount=nil
        completed=0; lastSample=0
        generation += 1
        if observing { SCContentSharingPicker.shared.remove(self); SCContentSharingPicker.shared.isActive = false; observing = false }
        stream?.stopCapture(completionHandler:nil); stream = nil
        panel?.delegate = nil; panel?.close(); panel = nil
        pipe = nil; cache = nil; framePending = false
    }
    func windowWillClose(_ notification:Notification) { stop(); status(L(.closed)) }
    func contentSharingPicker(_ picker: SCContentSharingPicker, didCancelFor stream:SCStream?) {
        DispatchQueue.main.async { self.stop(); self.status(L(.cancelled)) }
    }
    func contentSharingPickerStartDidFailWithError(_ error:Error) {
        DispatchQueue.main.async {self.stop(); self.status(error.localizedDescription)}
    }
    func contentSharingPicker(_ picker:SCContentSharingPicker,didUpdateWith filter:SCContentFilter,for stream:SCStream?) {
        DispatchQueue.main.async {
            guard self.observing else {return}
            do {try self.start(filter)} catch {self.stop(); self.status(error.localizedDescription)}
        }
    }
    private func start(_ filter:SCContentFilter) throws {
        guard filter.includedWindows.count == 1, let window = filter.includedWindows.first,
              let pid = window.owningApplication?.processID, JPLaunch.isJP(pid) else {
            throw JPError(L(.wrongWindow))
        }
        kind=JPLaunch.source(pid) ?? "unknown"
        guard kind != "unknown" else {throw JPError(L(.gone))}
        if kind=="game",UserDefaults.standard.bool(forKey:"JP.fx.measure"){
            timing=try WindowIntervals(folder:home.appendingPathComponent("Library/Application Support/AzurPromiliaJP/Measurements"))
        }
        let w = Int(filter.contentRect.width * CGFloat(filter.pointPixelScale)) & ~1
        let h = Int(filter.contentRect.height * CGFloat(filter.pointPixelScale)) & ~1
        let fx = try Spatial(width:w,height:h)
        report("start source=\(kind) input=\(w)x\(h) output=\(fx.output.width)x\(fx.output.height)")
        pipe = fx
        guard CVMetalTextureCacheCreate(nil,nil,fx.device,nil,&cache) == kCVReturnSuccess else {throw JPError(L(.frameCache))}
        let cfg = SCStreamConfiguration()
        cfg.width = w; cfg.height = h; cfg.queueDepth = 3; cfg.pixelFormat = kCVPixelFormatType_32BGRA
        cfg.minimumFrameInterval = CMTime(value:1,timescale:60)
        cfg.capturesAudio = false; cfg.showsCursor = false; cfg.ignoreShadowsSingleWindow = true
        let st = SCStream(filter:filter, configuration:cfg,delegate:self)
        try st.addStreamOutput(self,type:.screen,sampleHandlerQueue:.main)
        stream = st
        tick=CACurrentMediaTime()
        meter=Timer.scheduledTimer(withTimeInterval:1,repeats:true) { [weak self] _ in self?.updateMeter() }
        let size = NSSize(width:fx.output.width,height:fx.output.height)
        let scale = min(1, 1040/size.width, 660/size.height)
        let win = NSWindow(contentRect:NSRect(x:0,y:0,width:size.width*scale,height:size.height*scale),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
        win.isReleasedWhenClosed = false; win.delegate = self; win.contentAspectRatio = size
        win.title = "JP · MetalFX   \(w) × \(h) → \(fx.output.width) × \(fx.output.height)"
        layer.device = fx.device; layer.pixelFormat = .bgra8Unorm; layer.framebufferOnly = false
        win.contentView?.wantsLayer = true; win.contentView?.layer = layer; layer.drawableSize = size
        panel = win; win.center(); win.makeKeyAndOrderFront(nil)
        status(L(.waiting))
        st.startCapture { [weak self] error in
            if let e = error { DispatchQueue.main.async {if self?.stream === st { self?.stop(); self?.status(e.localizedDescription) }} }
        }
    }
    func stream(_ stream:SCStream,didStopWithError error:Error) {
        DispatchQueue.main.async { if self.stream === stream { self.stop(); self.status(error.localizedDescription) } }
    }
    func stream(_ stream:SCStream,didOutputSampleBuffer sample:CMSampleBuffer,of type:SCStreamOutputType) {
        guard self.stream === stream, type == .screen, sample.isValid,
              let info = (CMSampleBufferGetSampleAttachmentsArray(sample,createIfNecessary:false) as? [[SCStreamFrameInfo:Any]])?.first,
              let value=info[.status] as? Int, SCFrameStatus(rawValue:value) == .complete,
              let pix = sample.imageBuffer else {return}
        seen+=1
        timing?.add("window",sample.presentationTimeStamp.seconds)
        guard !framePending,
              let p = pipe, let cache, let cmd = p.queue.makeCommandBuffer(),
              CVPixelBufferGetWidth(pix)==p.input.width, CVPixelBufferGetHeight(pix)==p.input.height else {return}
        var source:CVMetalTexture?
        guard CVMetalTextureCacheCreateTextureFromImage(nil,cache,pix,nil,.bgra8Unorm,p.input.width,p.input.height,0,&source) == 0,
              let src=source, let tex=CVMetalTextureGetTexture(src) else {return}
        let size=CGSize(width:p.output.width,height:p.output.height)
        if layer.drawableSize != size {layer.drawableSize=size}
        guard let draw=layer.nextDrawable(), draw.texture.width==p.output.width, draw.texture.height==p.output.height,
              let a=cmd.makeBlitCommandEncoder() else {return}
        a.copy(from:tex,to:p.input); a.endEncoding(); p.encode(cmd)
        guard let b=cmd.makeBlitCommandEncoder() else {return}
        b.copy(from:p.output,to:draw.texture)
        let now=CACurrentMediaTime()
        let probe=now-lastSample >= 1 ? p.sample(b) : nil
        if probe != nil {lastSample=now}
        b.endEncoding()
        framePending=true
        let ticket=generation
        draw.addPresentedHandler { [weak self] d in
            guard d.presentedTime > 0 else {return}
            DispatchQueue.main.async {
                guard let self,self.generation==ticket else {return}
                self.presented+=1
                self.timing?.add("preview",d.presentedTime)
            }
        }
        cmd.present(draw)
        cmd.addCompletedHandler { [weak self,src,pix] done in
            withExtendedLifetime((src,pix)) {}
            DispatchQueue.main.async {
                guard let self,self.generation==ticket else{return}
                self.framePending=false
                if let e=done.error {self.stop(); self.status(e.localizedDescription)}
                else {
                    self.completed+=1
                    if let probe {
                        let lit=Spatial.nonblack(probe)
                        self.report("source=\(self.kind) frames=\(self.completed) nonblack=\(lit)/32")
                        self.litCount=lit
                    }
                }
            }
        }
        cmd.commit()
    }
}
