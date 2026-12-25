import AppKit

private let gold = NSColor(srgbRed: 1, green: 0.65, blue: 0.22, alpha: 1)
private let rose = NSColor(srgbRed: 1, green: 0.18, blue: 0.32, alpha: 1)
private let mint = NSColor(srgbRed: 0.05, green: 0.93, blue: 0.83, alpha: 1)
private let lilac = NSColor(srgbRed: 0.56, green: 0.36, blue: 1, alpha: 1)

private enum BulbTexture { case glass, glow, broken }

// Both layers pivot at the socket so they stay aligned as the wire moves.
private func bulb(_ color: NSColor, _ texture: BulbTexture) -> CGImage {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let c = CGContext(data: nil, width: 320, height: 320, bitsPerComponent: 8,
                      bytesPerRow: 0, space: space,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.translateBy(x: 160, y: 160)
    c.scaleBy(x: 4, y: -4)
    func gradient(_ colors: [NSColor], _ stops: [CGFloat]) -> CGGradient {
        CGGradient(colorsSpace: space, colors: colors.map(\.cgColor) as CFArray, locations: stops)!
    }

    let socket = CGPath(roundedRect: CGRect(x: -2.8, y: -1.3, width: 5.6, height: 3.9),
                        cornerWidth: 0.8, cornerHeight: 0.8, transform: nil)
    if texture == .glow {
        c.addRect(c.boundingBoxOfClipPath)
        c.addPath(socket)
        c.clip(using: .evenOdd)
        let center = CGPoint(x: 0, y: 7.5)
        let halo = gradient([0.88, 0.49, 0.22, 0.07, 0].map(color.withAlphaComponent),
                            [0, 0.14, 0.31, 0.62, 1])
        c.drawRadialGradient(halo, startCenter: center, startRadius: 0, endCenter: center, endRadius: 32, options: [])
    }

    let glass = CGMutablePath()
    glass.move(to: CGPoint(x: -2.2, y: 1.6))
    glass.addCurve(to: CGPoint(x: -4.1, y: 6.5), control1: CGPoint(x: -2.3, y: 3.5), control2: CGPoint(x: -4.1, y: 3.9))
    if texture == .broken {
        glass.addLine(to: CGPoint(x: -3.4, y: 9.6))
        glass.addLine(to: CGPoint(x: -1.3, y: 5.7))
        glass.addLine(to: CGPoint(x: 0.5, y: 8.3))
        glass.addLine(to: CGPoint(x: 2, y: 4.9))
        glass.addLine(to: CGPoint(x: 3.8, y: 7.8))
        glass.addLine(to: CGPoint(x: 4.1, y: 6.5))
    } else {
        glass.addCurve(to: CGPoint(x: 0, y: 12.9), control1: CGPoint(x: -4.1, y: 9.2), control2: CGPoint(x: -1.7, y: 12.9))
        glass.addCurve(to: CGPoint(x: 4.1, y: 6.5), control1: CGPoint(x: 1.7, y: 12.9), control2: CGPoint(x: 4.1, y: 9.2))
    }
    glass.addCurve(to: CGPoint(x: 2.2, y: 1.6), control1: CGPoint(x: 4.1, y: 3.9), control2: CGPoint(x: 2.3, y: 3.5))
    glass.closeSubpath()
    c.saveGState()
    c.addPath(glass)
    c.clip()
    c.saveGState()
    c.translateBy(x: 0, y: 7)
    c.scaleBy(x: 1, y: 1.52)
    let fill: CGGradient
    switch texture {
    case .glass:
        let tints = [0.64, 0.83, 0.54, 0.76].map { color.blended(withFraction: $0, of: .black)! }
        fill = gradient(tints, [0, 0.62, 0.88, 1])
    case .glow:
        fill = gradient([.white, color.blended(withFraction: 0.79, of: .white)!, color,
                         color.blended(withFraction: 0.36, of: .black)!, color],
                        [0, 0.26, 0.69, 0.9, 1])
    case .broken:
        fill = gradient([.black, color, .lightGray], [0, 0.78, 1])
    }
    c.drawRadialGradient(fill, startCenter: .zero, startRadius: 0,
                         endCenter: .zero, endRadius: 4.2, options: .drawsAfterEndLocation)
    c.restoreGState()
    c.setFillColor(NSColor.white.withAlphaComponent(0.94).cgColor)
    c.fillEllipse(in: CGRect(x: -3.2, y: 4.6, width: 1.1, height: 3.2))
    c.fillEllipse(in: CGRect(x: 1.5, y: 9.2, width: 0.75, height: 1.4))
    c.restoreGState()
    c.addPath(glass)
    c.setLineWidth(0.42)
    c.setStrokeColor(NSColor.white.withAlphaComponent(0.63).cgColor)
    c.strokePath()

    if texture == .glow { return c.makeImage()! }
    c.addPath(socket)
    c.clip()
    let brass = gradient([.black, .brown, .darkGray, .black, .brown], [0, 0.23, 0.45, 0.85, 1])
    c.drawLinearGradient(brass, start: CGPoint(x: -2.8, y: 0), end: CGPoint(x: 2.8, y: 0), options: [])
    c.setFillColor(gold.blended(withFraction: 0.48, of: .white)!.withAlphaComponent(0.73).cgColor)
    c.fill(CGRect(x: -2.8, y: -0.95, width: 5.6, height: 0.45))
    c.fill(CGRect(x: -2.8, y: 1.7, width: 5.6, height: 0.65))
    return c.makeImage()!
}

private let colors = [gold, rose, mint, lilac].map { (glass: bulb($0, .glass), glow: bulb($0, .glow)) }
private let brokenBulb = bulb(.darkGray, .broken)
private let pattern = [3, 0, 1, 0, 2, 3, 0, 1, 0, 1, 0, 2]

struct Light {
    let rest: CGPoint
    let tilt: CGFloat
    var pull: CGFloat = 0
    var velocity: CGFloat = 0
    private var passes: [TimeInterval] = []
    var isBroken: Bool { passes.count == 3 }

    mutating func enter(at time: TimeInterval) {
        guard !isBroken else { return }
        passes.removeAll { time - $0 > 2 }
        passes.append(time)
    }

    mutating func repair() {
        passes.removeAll()
    }

    func contains(_ point: CGPoint) -> Bool {
        let drop = rest.y - point.y
        return abs(point.x - rest.x) < 16 && drop >= -6 && drop <= 18 + 20 * pull
    }

    static func strand(width: CGFloat, top: CGFloat) -> [Light] {
        let intervals = max(1, Int(((width - 72) / 46).rounded()))
        let left = Light(rest: CGPoint(x: 5, y: top - 36), tilt: 0.55)
        var lights = [left]
        for i in 0...intervals {
            let x = 36 + (width - 72) * CGFloat(i) / CGFloat(intervals)
            let drop = 3.9 + 1.25 * sin(CGFloat(i) * 1.31) + 0.65 * sin(CGFloat(i) * 0.73)
            let tilt = 0.23 * sin(CGFloat(i) * 2.35) - 0.1 * cos(CGFloat(i) * 1.53)
            lights.append(Light(rest: CGPoint(x: x, y: top - drop), tilt: tilt))
        }
        lights.append(Light(rest: CGPoint(x: width - left.rest.x, y: left.rest.y), tilt: -left.tilt))
        return lights
    }

    mutating func update(mouse: CGPoint?, dt: CGFloat, reducedMotion: Bool) -> Bool {
        var target: CGFloat = 0
        if let mouse {
            let dy = max(0, abs(mouse.y - rest.y + 7) - 7)
            let distance = hypot(mouse.x - rest.x, 2.3 * dy)
            if distance < 96 { target = 0.5 + 0.5 * cos(.pi * distance / 96) }
        }
        velocity += ((target - pull) * 290 - 23 * velocity) * dt
        pull += velocity * dt
        if reducedMotion || (abs(target - pull) < 0.001 && abs(velocity) < 0.01) {
            pull = target
            velocity = 0
            return false
        }
        return true
    }
}

private func cord(through points: [CGPoint], to anchor: CGPoint) -> CGPath {
    let path = CGMutablePath()
    path.move(to: points[0])
    for i in 1..<points.count {
        let a = points[i - 1], b = points[i]
        // Quarter ellipses turn the corners and meet the horizontal strand tangentially.
        let dx = b.x - a.x, dy = b.y - a.y
        var left = CGPoint(x: a.x + dx / 3, y: a.y)
        var right = CGPoint(x: b.x - dx / 3, y: b.y)
        if i == 1 {
            left = CGPoint(x: a.x, y: a.y + 0.552 * dy)
            right.x = b.x - 0.552 * dx
        } else if i == points.count - 1 {
            left.x = a.x + 0.552 * dx
            right = CGPoint(x: b.x, y: b.y - 0.552 * dy)
        } else {
            if i > 2 { left.y += (b.y - points[i - 2].y) / 6 }
            if i < points.count - 2 { right.y -= (points[i + 1].y - a.y) / 6 }
        }
        path.addCurve(to: b, control1: left, control2: right)
    }
    let end = points.last!
    let midY = (end.y + anchor.y) / 2
    path.addCurve(to: anchor, control1: CGPoint(x: end.x, y: midY), control2: CGPoint(x: anchor.x, y: midY))
    return path
}

final class Strand: NSPanel {
    private let wire = CAShapeLayer()
    private let switchPanel: NSPanel
    private let anchor: CGPoint
    private let modeLabel = CATextLayer()
    let modeButton = ModeButton()
    private var modeStart = CACurrentMediaTime()
    var mode: LightMode {
        didSet {
            modeStart = CACurrentMediaTime()
            for i in lights.indices where !lights[i].isBroken && i != hovered {
                startLighting(i)
            }
            modeButton.show(mode)
            showModeName()
        }
    }
    private var lights: [Light]
    private var bulbs: [(glass: CALayer, glow: CALayer)] = []
    private var link: CADisplayLink!
    private var mouse: CGPoint?
    private var hovered: Int?
    private var colorBeforeHover: AnyObject?
    private var blinkTimer: Timer?
    private let reducedMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion

    init(screen: NSScreen, mode: LightMode = .twinkle) {
        let top = min(screen.visibleFrame.maxY, screen.frame.maxY - screen.safeAreaInsets.top)
        let rect = NSRect(x: screen.frame.minX, y: top - 112, width: screen.frame.width, height: 112)
        self.mode = mode
        let buttonFrame = NSRect(x: rect.maxX - 19, y: top - 102, width: 18, height: 24)
        anchor = CGPoint(x: buttonFrame.midX - rect.minX, y: buttonFrame.midY - rect.minY)
        switchPanel = NSPanel(contentRect: buttonFrame, styleMask: [.borderless, .nonactivatingPanel],
                              backing: .buffered, defer: false)
        lights = Light.strand(width: rect.width, top: rect.height)
        super.init(contentRect: rect, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        ignoresMouseEvents = true
        setAccessibilityElement(false)
        level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue - 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        animationBehavior = .none

        let view = contentView!
        view.wantsLayer = true
        let root = view.layer!
        wire.frame = view.bounds
        wire.contentsScale = screen.backingScaleFactor
        wire.fillColor = nil
        wire.strokeColor = NSColor(srgbRed: 0.96, green: 0.74, blue: 0.45, alpha: 0.58).cgColor
        wire.lineWidth = 1.2
        wire.shadowColor = NSColor.brown.cgColor
        wire.shadowOpacity = 0.85
        wire.shadowRadius = 1.5
        wire.shadowOffset = .zero
        wire.path = cord(through: lights.map(\.rest), to: anchor)
        root.addSublayer(wire)

        for (i, light) in lights.enumerated() {
            let lamp = CALayer()
            lamp.bounds = CGRect(x: 0, y: 0, width: 80, height: 80)
            lamp.position = light.rest
            lamp.setAffineTransform(CGAffineTransform(rotationAngle: light.tilt))
            let color = colors[pattern[i % pattern.count]]
            lamp.contents = color.glass
            let glow = CALayer()
            glow.frame = lamp.bounds
            glow.contents = color.glow
            lamp.addSublayer(glow)
            root.addSublayer(lamp)
            bulbs.append((lamp, glow))
            startLighting(i)
        }
        modeLabel.contentsScale = screen.backingScaleFactor
        modeLabel.frame = CGRect(x: anchor.x - 68, y: anchor.y - 9, width: 56, height: 18)
        modeLabel.cornerRadius = 9
        modeLabel.backgroundColor = NSColor(white: 0.06, alpha: 0.83).cgColor
        modeLabel.alignmentMode = .center
        modeLabel.opacity = 0
        root.addSublayer(modeLabel)

        // Keep only the switch clickable, even over full-screen apps.
        switchPanel.backgroundColor = .clear
        switchPanel.isOpaque = false
        switchPanel.hasShadow = false
        switchPanel.hidesOnDeactivate = false
        switchPanel.level = level
        switchPanel.collectionBehavior = collectionBehavior
        switchPanel.animationBehavior = .none
        switchPanel.title = "Christmas Lights"
        modeButton.isBordered = false
        modeButton.setAccessibilityElement(true)
        modeButton.imagePosition = .imageOnly
        modeButton.show(mode)
        modeButton.frame = switchPanel.contentView!.bounds
        switchPanel.contentView!.addSubview(modeButton)
        link = view.displayLink(target: self, selector: #selector(animate))
        link.isPaused = true
        link.add(to: .main, forMode: .common)
        orderFrontRegardless()
        switchPanel.orderFrontRegardless()
        mouseMoved(NSEvent.mouseLocation)
    }

    func mouseMoved(_ point: NSPoint) {
        let inside = frame.insetBy(dx: -1, dy: -1).contains(point)
        guard inside || mouse != nil else { return }
        mouse = inside ? convertPoint(fromScreen: point) : nil
        updateHover()
        link.isPaused = false
    }

    private func showModeName() {
        modeLabel.string = NSAttributedString(string: mode.rawValue, attributes: [
            .font: NSFont.systemFont(ofSize: 10.5, weight: .medium),
            .foregroundColor: NSColor.white, .baselineOffset: -2
        ])
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [1, 1, 0]
        fade.keyTimes = [0, 0.8, 1]
        fade.duration = 1.1
        modeLabel.add(fade, forKey: "mode")
    }

    private func startLighting(_ i: Int) {
        guard !reducedMotion, let animation = mode.brightness(at: i) else {
            bulbs[i].glow.removeAnimation(forKey: "brightness")
            return
        }
        animation.beginTime = modeStart
        bulbs[i].glow.add(animation, forKey: "brightness")
    }

    private func updateHover() {
        let next = mouse.flatMap { point in lights.firstIndex { $0.contains(point) } }
        guard next != hovered else { return }
        blinkTimer?.invalidate()
        if let i = hovered, !lights[i].isBroken { startLighting(i) }
        hovered = next
        guard let i = next, !lights[i].isBroken else { return }
        lights[i].enter(at: CACurrentMediaTime())
        if lights[i].isBroken {
            shatter(i)
            return
        }
        colorBeforeHover = bulbs[i].glass.contents as AnyObject?
        changeHoveredColor()
        startBlink(i)
    }

    private func startBlink(_ i: Int) {
        guard !reducedMotion else { return }
        let blink = CAKeyframeAnimation(keyPath: "opacity")
        blink.values = [0, 1, 1, 0]
        blink.keyTimes = [0, 0.26, 0.76, 1]
        blink.duration = 0.6
        blink.repeatCount = .infinity
        bulbs[i].glow.add(blink, forKey: "brightness")
        blinkTimer = Timer.scheduledTimer(timeInterval: blink.duration, target: self,
                                          selector: #selector(changeHoveredColor), userInfo: nil, repeats: true)
    }

    @objc private func changeHoveredColor() {
        guard let i = hovered, !lights[i].isBroken else { return }
        recolor(i)
    }

    func changeRandomBulb() {
        let idle = lights.indices.filter { $0 != hovered && !lights[$0].isBroken }
        if let i = idle.randomElement() { recolor(i) }
    }

    private func recolor(_ i: Int) {
        let lamp = bulbs[i]
        let previous = i == hovered ? colorBeforeHover : nil
        CATransaction.begin()
        CATransaction.setDisableActions(i == hovered || reducedMotion)
        CATransaction.setAnimationDuration(0.8)
        let current = lamp.glass.contents as AnyObject?
        let color = colors.filter { $0.glass !== current && $0.glass !== previous }.randomElement()!
        lamp.glass.contents = color.glass
        lamp.glow.contents = color.glow
        CATransaction.commit()
    }

    private func shatter(_ i: Int) {
        let (lamp, glow) = bulbs[i]
        let savedColor = lamp.contents
        glow.removeAnimation(forKey: "brightness")
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        glow.isHidden = true
        lamp.contents = brokenBulb
        if !reducedMotion { scatterGlass(from: lamp) }
        CATransaction.commit()

        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            guard let self else { return }
            self.lights[i].repair()
            lamp.contents = savedColor
            glow.isHidden = false
            if self.hovered == i {
                self.colorBeforeHover = savedColor as AnyObject?
                self.startBlink(i)
            } else {
                self.startLighting(i)
            }
        }
    }

    private func scatterGlass(from lamp: CALayer) {
        let debris = CALayer()
        debris.position = lamp.convert(CGPoint(x: 40, y: 31), to: lamp.superlayer)
        lamp.superlayer?.addSublayer(debris)
        let triangle = CGMutablePath()
        triangle.addLines(between: [CGPoint(x: -1.6, y: 1.5), CGPoint(x: 1.6, y: 2), CGPoint(x: 0, y: -3)])
        triangle.closeSubpath()
        for offset in -2...2 {
            let piece = CAShapeLayer()
            piece.path = triangle
            piece.fillColor = NSColor(srgbRed: 0.75, green: 0.9, blue: 1, alpha: 0.8).cgColor
            piece.strokeColor = NSColor.white.cgColor
            piece.lineWidth = 0.4
            piece.opacity = 0
            debris.addSublayer(piece)

            let dx = CGFloat(offset) * 20 + .random(in: -6...6)
            let arc = CGMutablePath()
            arc.move(to: .zero)
            arc.addQuadCurve(to: CGPoint(x: dx, y: -70), control: CGPoint(x: dx / 2, y: .random(in: -8...20)))
            let fall = CAKeyframeAnimation(keyPath: "position")
            fall.path = arc
            let spin = CABasicAnimation(keyPath: "transform.rotation")
            spin.toValue = Double.random(in: -10...10)
            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = 1
            for animation in [fall, spin, fade] {
                animation.duration = 0.48
                piece.add(animation, forKey: nil)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { debris.removeFromSuperlayer() }
    }

    @objc private func animate() {
        let dt = min(link.targetTimestamp - link.timestamp, 1.0 / 30)
        var moving = false
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for i in lights.indices {
            if lights[i].update(mouse: mouse, dt: dt, reducedMotion: reducedMotion) { moving = true }
            let amount = lights[i].pull
            let scale = 1 + amount * 0.92
            var point = lights[i].rest
            if !reducedMotion { point.y -= amount * 11 }
            bulbs[i].glass.position = point
            let tilt = CGAffineTransform(rotationAngle: lights[i].tilt)
            bulbs[i].glass.setAffineTransform(tilt.scaledBy(x: scale, y: scale))
        }
        wire.path = cord(through: bulbs.map(\.glass.position), to: anchor)
        CATransaction.commit()
        link.isPaused = !moving
    }

    override func close() {
        blinkTimer?.invalidate()
        link.invalidate()
        switchPanel.close()
        super.close()
    }
}
