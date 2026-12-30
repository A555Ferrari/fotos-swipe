import Cocoa
let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r)
func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ rad: CGFloat, _ c: NSColor, _ rot: CGFloat = 0) { NSGraphicsContext.saveGraphicsState(); let t = NSAffineTransform(); t.translateX(by: x, yBy: y); t.rotate(byDegrees: rot); t.concat(); c.setFill(); NSBezierPath(roundedRect: NSRect(x: -w/2, y: -h/2, width: w, height: h), xRadius: rad, yRadius: rad).fill(); NSGraphicsContext.restoreGraphicsState() }
box(512, 512, 824, 824, 185, NSColor(white: 0.11, alpha: 1))
box(400, 510, 330, 440, 40, NSColor(red: 0.9, green: 0.33, blue: 0.29, alpha: 1), 14)
box(624, 510, 330, 440, 40, NSColor(red: 0.25, green: 0.64, blue: 0.36, alpha: 1), -14)
box(512, 520, 350, 460, 40, .white)
NSColor(white: 0.11, alpha: 1).setFill(); let p = NSBezierPath(); p.move(to: NSPoint(x: 375, y: 370)); p.line(to: NSPoint(x: 480, y: 540)); p.line(to: NSPoint(x: 545, y: 440)); p.line(to: NSPoint(x: 590, y: 500)); p.line(to: NSPoint(x: 650, y: 370)); p.close(); p.fill()
NSBezierPath(ovalIn: NSRect(x: 560, y: 590, width: 70, height: 70)).fill()
try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
