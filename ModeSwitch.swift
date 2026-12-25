import AppKit

enum LightMode: String, CaseIterable {
    case twinkle = "Twinkle", chase = "Chase", pulse = "Pulse", steady = "Steady"

    var next: LightMode {
        let modes = Self.allCases
        return modes[(modes.firstIndex(of: self)! + 1) % modes.count]
    }

    var symbol: String {
        switch self {
        case .twinkle: "sparkles"
        case .chase: "chevron.right.2"
        case .pulse: "waveform.path"
        case .steady: "sun.max.fill"
        }
    }

    func brightness(at index: Int) -> CAKeyframeAnimation? {
        let animation = CAKeyframeAnimation(keyPath: "opacity")
        animation.repeatCount = .infinity
        animation.calculationMode = .cubic
        switch self {
        case .twinkle:
            animation.values = [1, 0.81, 0.98, 0.89, 1]
            animation.duration = Double.random(in: 3...6)
            animation.timeOffset = Double.random(in: 0...animation.duration)
        case .chase:
            animation.values = [1, 0.72, 0.3, 0.04, 0, 0.04, 0.42, 1]
            animation.duration = 2.1
            animation.timeOffset = animation.duration - (Double(index) * 0.17).truncatingRemainder(dividingBy: animation.duration)
        case .pulse:
            animation.values = [1, 0.6, 0, 0.6, 1]
            animation.duration = 3.2
        case .steady:
            return nil
        }
        return animation
    }
}

final class ModeButton: NSButton {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .pointingHand)
    }

    func show(_ mode: LightMode) {
        let symbol = NSImage(systemSymbolName: mode.symbol, accessibilityDescription: nil)
        image = symbol?.withSymbolConfiguration(.init(pointSize: 7.5, weight: .medium))
        contentTintColor = NSColor(srgbRed: 1, green: 0.92, blue: 0.76, alpha: 0.84)
        toolTip = "\(mode.rawValue) • Click for \(mode.next.rawValue)"
        setAccessibilityLabel("Christmas Lights, \(mode.rawValue). Switch to \(mode.next.rawValue)")
    }

    override func draw(_ dirtyRect: NSRect) {
        let face = NSBezierPath(roundedRect: bounds.insetBy(dx: 3.35, dy: 2.35), xRadius: 5.65, yRadius: 5.65)
        let green = NSColor(srgbRed: 0.11, green: 0.24, blue: 0.21, alpha: 1)
        NSGradient(starting: green, ending: .black)?.draw(in: face, angle: isHighlighted ? -90 : 90)
        NSColor(srgbRed: 0.95, green: 0.74, blue: 0.45, alpha: 0.66).setStroke()
        face.lineWidth = 0.7
        face.stroke()
        super.draw(dirtyRect)
    }
}
