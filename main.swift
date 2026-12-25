import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var strands: [Strand] = []
    private var monitor: Any?
    private var showing = true
    private var mode = LightMode.twinkle

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button?.image = NSImage(named: "LightsTemplate")
        item.button?.setAccessibilityLabel("Christmas Lights")
        item.button?.toolTip = "Christmas Lights"
        let menu = NSMenu()
        menu.addItem(withTitle: "Hide Lights", action: #selector(toggle), keyEquivalent: "h").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Christmas Lights", action: #selector(NSApp.terminate), keyEquivalent: "q")
        item.menu = menu
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(refresh),
            name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(refresh),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(refresh),
            name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
        refresh()
        Timer.scheduledTimer(timeInterval: 5, target: self, selector: #selector(changeRandomBulb),
                             userInfo: nil, repeats: true)
    }

    @objc private func changeRandomBulb() {
        guard mode != .steady else { return }
        strands.randomElement()?.changeRandomBulb()
    }

    @objc private func cycleMode() {
        mode = mode.next
        strands.forEach { $0.mode = mode }
    }

    @objc private func toggle(_ sender: NSMenuItem) {
        showing.toggle()
        sender.title = showing ? "Hide Lights" : "Show Lights"
        refresh()
    }

    @objc private func refresh() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        strands.forEach { $0.close() }
        strands = []
        guard showing else { return }
        strands = NSScreen.screens.map { screen in
            let strand = Strand(screen: screen, mode: mode)
            strand.modeButton.target = self
            strand.modeButton.action = #selector(cycleMode)
            return strand
        }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged]) {
            [weak self] _ in
            let point = NSEvent.mouseLocation
            self?.strands.forEach { $0.mouseMoved(point) }
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
