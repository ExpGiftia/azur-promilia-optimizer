import AppKit

let folder = URL(fileURLWithPath:CommandLine.arguments[1])
func color(_ r:Double,_ g:Double,_ b:Double,_ a:Double=1) -> NSColor {
    NSColor(srgbRed:r,green:g,blue:b,alpha:a)
}
func star(_ x:Double,_ y:Double,_ radius:Double,_ fill:NSColor) {
    let star = NSBezierPath()
    star.move(to:NSPoint(x:x,y:y+radius))
    for i in 0..<4 {
        let t = Double(i) * .pi / 2
        func pt(_ dx:Double,_ dy:Double) -> NSPoint {
            NSPoint(x:x+radius*(cos(t)*dx+sin(t)*dy),y:y+radius*(cos(t)*dy-sin(t)*dx))
        }
        star.curve(to:pt(1,0),controlPoint1:pt(0.15,0.24),controlPoint2:pt(0.24,0.15))
    }
    fill.setFill()
    star.fill()
}
for size in [16,32,128,256,512] {
    for scale in [1,2] {
        let n=size*scale
        let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n,pixelsHigh:n,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        let ctx=NSGraphicsContext(bitmapImageRep:rep)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current=ctx
        ctx.cgContext.scaleBy(x:Double(n)/1024,y:Double(n)/1024)
        let tile=NSBezierPath(roundedRect:NSRect(x:88,y:88,width:848,height:848),xRadius:196,yRadius:196)
        NSGradient(colors:[color(0.035,0.08,0.34),color(0.08,0.29,0.82),color(0.1,0.76,1)])!.draw(in:tile,angle:60)
        let ring=NSBezierPath(ovalIn:NSRect(x:-368,y:-114,width:736,height:228))
        var transform=AffineTransform()
        transform.translate(x:512,y:500)
        transform.rotate(byDegrees:31)
        ring.transform(using:transform)
        color(0.58,0.93,1,0.85).setStroke()
        ring.lineWidth=21
        ring.stroke()
        star(482,509,290,.white)
        star(704,743,87,color(0.8,1,1))
        star(735,324,49,color(0.42,0.94,1))
        NSGraphicsContext.restoreGraphicsState()
        let file="icon_\(size)x\(size)"+(scale==1 ? "" : "@2x")+".png"
        try rep.representation(using:.png,properties:[:])!.write(to:folder.appendingPathComponent(file))
    }
}
