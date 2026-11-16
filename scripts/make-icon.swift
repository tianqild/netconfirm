// 生成 App 图标：swift scripts/make-icon.swift  → Resources/AppIcon.icns
import AppKit

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px) / 1024 // 以 1024 画布设计

    // 背景：macOS 图标网格（824 方块，四周留 100）
    let bg = NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
    let squircle = NSBezierPath(roundedRect: bg, xRadius: 185 * s, yRadius: 185 * s)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
    shadow.shadowBlurRadius = 20 * s
    shadow.shadowOffset = NSSize(width: 0, height: -8 * s)
    shadow.set()
    NSColor(calibratedRed: 0.07, green: 0.16, blue: 0.32, alpha: 1).setFill()
    squircle.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGradient(colors: [
        NSColor(calibratedRed: 0.13, green: 0.36, blue: 0.62, alpha: 1),
        NSColor(calibratedRed: 0.05, green: 0.13, blue: 0.29, alpha: 1),
    ])!.draw(in: squircle, angle: -90)

    // 地球：外圈 + 经线 + 纬线
    let c = NSPoint(x: 470 * s, y: 545 * s)
    let r: CGFloat = 245 * s
    NSColor.white.withAlphaComponent(0.92).setStroke()
    func stroke(_ p: NSBezierPath, _ w: CGFloat) { p.lineWidth = w * s; p.stroke() }
    stroke(NSBezierPath(ovalIn: NSRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)), 30)
    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(ovalIn: NSRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)).addClip()
    stroke(NSBezierPath(ovalIn: NSRect(x: c.x - r * 0.45, y: c.y - r, width: r * 0.9, height: 2 * r)), 22)
    let meridian = NSBezierPath()
    meridian.move(to: NSPoint(x: c.x, y: c.y - r)); meridian.line(to: NSPoint(x: c.x, y: c.y + r))
    stroke(meridian, 22)
    for dy in [-0.5, 0.0, 0.5] {
        let y = c.y + r * CGFloat(dy)
        let l = NSBezierPath()
        l.move(to: NSPoint(x: c.x - r, y: y)); l.line(to: NSPoint(x: c.x + r, y: y))
        stroke(l, 22)
    }
    NSGraphicsContext.restoreGraphicsState()

    // 右下角绿色状态灯 + 对勾
    let bc = NSPoint(x: 695 * s, y: 320 * s)
    let br: CGFloat = 150 * s
    let badge = NSBezierPath(ovalIn: NSRect(x: bc.x - br, y: bc.y - br, width: 2 * br, height: 2 * br))
    NSColor(calibratedRed: 0.05, green: 0.13, blue: 0.29, alpha: 1).setStroke()
    badge.lineWidth = 36 * s
    badge.stroke()
    NSGradient(colors: [
        NSColor(calibratedRed: 0.36, green: 0.86, blue: 0.42, alpha: 1),
        NSColor(calibratedRed: 0.12, green: 0.66, blue: 0.27, alpha: 1),
    ])!.draw(in: badge, angle: -90)
    let check = NSBezierPath()
    check.move(to: NSPoint(x: bc.x - 72 * s, y: bc.y + 2 * s))
    check.line(to: NSPoint(x: bc.x - 20 * s, y: bc.y - 52 * s))
    check.line(to: NSPoint(x: bc.x + 78 * s, y: bc.y + 58 * s))
    check.lineWidth = 36 * s
    check.lineCapStyle = .round
    check.lineJoinStyle = .round
    NSColor.white.setStroke()
    check.stroke()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let root = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
let iconset = root.appendingPathComponent("build/AppIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try render(base).write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try render(base * 2).write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
print(iconset.path)
