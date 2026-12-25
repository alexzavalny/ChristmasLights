// swiftc Lights.swift ModeSwitch.swift Tests.swift -o /tmp/test-lights && /tmp/test-lights
import AppKit

@main
struct Tests {
    static func main() {
        var mode = LightMode.twinkle
        for expected in [LightMode.chase, .pulse, .steady, .twinkle] {
            mode = mode.next
            precondition(mode == expected)
        }
        precondition(LightMode.steady.brightness(at: 0) == nil)
        for mode in [LightMode.chase, .pulse] {
            let brightness = (mode.brightness(at: 0)!.values as! [NSNumber]).map(\.doubleValue)
            precondition(brightness.min() == 0 && brightness.max() == 1)
        }
        precondition(LightMode.chase.brightness(at: 0)?.timeOffset != LightMode.chase.brightness(at: 1)?.timeOffset)
        precondition(LightMode.pulse.brightness(at: 0)?.timeOffset == LightMode.pulse.brightness(at: 1)?.timeOffset)
        for width: CGFloat in [1024, 1440, 2560, 3440] {
            let lights = Light.strand(width: width, top: 112)
            let left = lights.first!, right = lights.last!
            precondition(left.rest.x + right.rest.x == width && left.rest.y == right.rest.y)
            precondition(left.tilt == -right.tilt)
            precondition(right.contains(CGPoint(x: width - 9, y: 112 - 43)))
            for (a, b) in zip(lights, lights.dropFirst()) {
                precondition(a.rest.x < b.rest.x && b.rest.x < width)
                precondition((2...36).contains(112 - a.rest.y))
            }
            for light in lights {
                let center = light.rest.x + 7.5 * sin(light.tilt)
                precondition((4.1...width - 4.1).contains(center))
            }
        }

        var strand = Light.strand(width: 1440, top: 112)
        strand[3].enter(at: 0)
        strand[3].enter(at: 1.8)
        strand[4].enter(at: 1.9)
        strand[3].enter(at: 2.1)
        precondition(!strand[3].isBroken)
        strand[3].enter(at: 2.4)
        precondition(strand[3].isBroken && !strand[4].isBroken)
        strand[3].enter(at: 6)
        precondition(strand[3].isBroken)
        strand[3].repair()
        strand[3].enter(at: 7.5)
        strand[3].enter(at: 7.8)
        precondition(!strand[3].isBroken)

        for hz: CGFloat in [30, 60, 120] {
            var lights = Light.strand(width: 1440, top: 112)
            let socket = lights[5].rest
            let mouse = CGPoint(x: socket.x, y: socket.y - 8)
            let tip = CGPoint(x: socket.x, y: socket.y - 32)
            precondition(lights.indices.filter { lights[$0].contains(mouse) } == [5])
            precondition(!lights[5].contains(tip))
            for point in [mouse, nil] {
                for _ in 0..<Int(hz) {
                    for i in lights.indices {
                        _ = lights[i].update(mouse: point, dt: 1 / hz, reducedMotion: false)
                    }
                }
                if point != nil {
                    precondition(lights[5].pull == 1 && (0.25...0.75).contains(lights[4].pull))
                    precondition(lights[5].contains(tip))
                    precondition(lights[2].pull == 0)
                } else {
                    precondition(lights.allSatisfy { $0.pull == 0 && $0.velocity == 0 })
                }
            }
            precondition(!lights[5].update(mouse: mouse, dt: 1 / hz, reducedMotion: true))
            precondition(lights[5].pull == 1)
        }
    }
}
