import AppKit

// MARK: - Palette & sprites

func hex(_ v: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((v >> 16) & 0xff) / 255,
            green: CGFloat((v >> 8) & 0xff) / 255,
            blue: CGFloat(v & 0xff) / 255, alpha: 1)
}

let palette: [Character: NSColor] = [
    "O": hex(0x1b1640), // outline
    "F": hex(0xf4a64a), // fur
    "D": hex(0xd9822b), // stripe
    "L": hex(0xffe2b8), // light fur
    "E": hex(0x1b1640), // eye
    "W": hex(0xffffff), // highlight
    "P": hex(0xff8fa3), // pink
]

enum Sprites {
    static let head = [
        ".OO..........OO...",
        "OPFO........OFPO..",
        "OFFFOOOOOOOOFFFO..",
        "OFFFFFDFFDFFFFFO..",
        "OFFFFFFFFFFFFFFO..",
    ]
    static let eyesOpen = [
        "OFFWEFFFFFFWEFFO..",
        "OFFEEFFFFFFEEFFO..",
    ]
    static let eyesClosed = [
        "OFFFFFFFFFFFFFFO..",
        "OFFEEFFFFFFEEFFO..",
    ]
    static let eyesHappy = [
        "OFFFEFFFFFFEFFFO..",
        "OFFEFEFFFFEFEFFO..",
    ]
    static let lower = [
        "OFPPFFFOOFFFPPFO..",
        "OFFFFFOFFOFFFFFOO.",
        ".OFFFFFFFFFFFFOOFO",
        "..OFFLLLLLLFFO.OFO",
        ".OFFFLLLLLLFFFOOFO",
        ".OFFFLLLLLLFFFOFFO",
        ".OFFFFFFFFFFFFFFO.",
    ]
    static let legsStand = [
        ".OFFOOOOOOOOFFOO..",
        ".OLLO......OLLO...",
        "..OO........OO....",
    ]
    static let legsA = [
        ".OLLOOOOOOOOFFOO..",
        "..OO.......OLLO...",
        "............OO....",
    ]
    static let legsB = [
        ".OFFOOOOOOOOLLOO..",
        ".OLLO.......OO....",
        "..OO..............",
    ]
    static let heart = [
        ".OO.OO.",
        "OPPOPPO",
        "OPPPPPO",
        ".OPPPO.",
        "..OPO..",
        "...O...",
    ]
    static func cat(eyes: [String], legs: [String]) -> [String] {
        head + eyes + lower + legs
    }
}

// MARK: - View

final class PetView: NSView {
    weak var pet: Pet?
    override var isFlipped: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func draw(_ dirtyRect: NSRect) { pet?.render(in: bounds) }
    override func mouseDown(with event: NSEvent) { pet?.mouseDown() }
    override func mouseDragged(with event: NSEvent) { pet?.mouseDragged() }
    override func mouseUp(with event: NSEvent) { pet?.mouseUp() }
    override func rightMouseDown(with event: NSEvent) {
        if let menu = pet?.menu { NSMenu.popUpContextMenu(menu, with: event, for: self) }
    }
}

// MARK: - Pet

enum Mode { case sit, walk, sleep, happy, held, fall }

final class Pet: NSObject {
    let scale: CGFloat = 4
    let winSize = NSSize(width: 110, height: 130)

    let panel: NSPanel
    let view: PetView
    var statusItem: NSStatusItem!
    var menu: NSMenu!

    var mode: Mode = .sit
    var modeTime: Double = 3
    var dir: CGFloat = 1
    var x: CGFloat = 0
    var y: CGFloat = 0
    var vy: CGFloat = 0
    var clock: Double = 0
    var modeClock: Double = 0
    var walkFrame = false
    var frameTimer: Double = 0
    var blinkIn: Double = 3
    var blinking: Double = 0
    var idleCount = 0

    var dragStart = NSPoint.zero
    var winStart = NSPoint.zero
    var moved = false

    var lastTick = Date()

    override init() {
        panel = NSPanel(contentRect: NSRect(origin: .zero, size: winSize),
                        styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        view = PetView(frame: NSRect(origin: .zero, size: winSize))
        super.init()

        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        panel.hidesOnDeactivate = false
        view.pet = self
        panel.contentView = view

        let vf = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        x = vf.midX - winSize.width / 2
        y = vf.minY
        panel.setFrameOrigin(NSPoint(x: x, y: y))
        panel.orderFrontRegardless()

        setupMenu()

        let timer = Timer(timeInterval: 1.0 / 30.0, target: self,
                          selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(timer, forMode: .common)
    }

    // MARK: Menu

    func setupMenu() {
        menu = NSMenu()
        func add(_ title: String, _ sel: Selector, _ key: String = "") {
            let item = NSMenuItem(title: title, action: sel, keyEquivalent: key)
            item.target = self
            menu.addItem(item)
        }
        add("Claude 열기", #selector(menuOpenClaude))
        menu.addItem(.separator())
        add("산책하기", #selector(menuWalk))
        add("앉기", #selector(menuSit))
        add("재우기", #selector(menuSleep))
        add("쓰다듬기", #selector(menuPet))
        menu.addItem(.separator())
        add("화면 가운데로 부르기", #selector(menuCall))
        menu.addItem(.separator())
        add("냥펫 종료", #selector(menuQuit), "q")

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "🐈"
        statusItem.menu = menu
    }

    @objc func menuOpenClaude() { setMode(.happy, 1.4); openClaude() }
    @objc func menuWalk() { startWalk() }
    @objc func menuSit() { setMode(.sit, Double.random(in: 4...8)) }
    @objc func menuSleep() { setMode(.sleep, Double.random(in: 30...60)) }
    @objc func menuPet() { setMode(.happy, 1.4) }
    @objc func menuCall() {
        let vf = screenFrame()
        x = vf.midX - winSize.width / 2
        y = vf.minY
        setMode(.happy, 1.4)
    }
    @objc func menuQuit() { NSApp.terminate(nil) }

    // MARK: State

    func setMode(_ m: Mode, _ t: Double) {
        mode = m
        modeTime = t
        modeClock = 0
    }

    func startWalk() {
        dir = Bool.random() ? 1 : -1
        setMode(.walk, Double.random(in: 3...8))
    }

    func screenFrame() -> NSRect {
        (panel.screen ?? NSScreen.main ?? NSScreen.screens[0]).visibleFrame
    }

    @objc func tick() {
        let now = Date()
        let dt = min(now.timeIntervalSince(lastTick), 0.1)
        lastTick = now
        clock += dt
        modeClock += dt

        let vf = screenFrame()
        let minX = vf.minX - 8
        let maxX = vf.maxX - winSize.width + 8
        let ground = vf.minY

        // blinking
        if blinking > 0 { blinking -= dt }
        blinkIn -= dt
        if blinkIn <= 0 {
            blinking = 0.15
            blinkIn = Double.random(in: 2...5)
        }

        switch mode {
        case .sit:
            y = ground
            modeTime -= dt
            if modeTime <= 0 {
                idleCount += 1
                let r = Double.random(in: 0...1)
                if idleCount >= 3 && r < 0.3 {
                    idleCount = 0
                    setMode(.sleep, Double.random(in: 25...50))
                } else if r < 0.7 {
                    startWalk()
                } else {
                    setMode(.sit, Double.random(in: 2...5))
                }
            }
        case .walk:
            y = ground
            x += dir * 38 * CGFloat(dt)
            if x < minX { x = minX; dir = 1 }
            if x > maxX { x = maxX; dir = -1 }
            frameTimer += dt
            if frameTimer > 0.18 { frameTimer = 0; walkFrame.toggle() }
            modeTime -= dt
            if modeTime <= 0 { setMode(.sit, Double.random(in: 3...7)) }
        case .sleep:
            y = ground
            modeTime -= dt
            if modeTime <= 0 { setMode(.sit, Double.random(in: 3...6)) }
        case .happy:
            y = ground
            modeTime -= dt
            if modeTime <= 0 { idleCount = 0; setMode(.sit, Double.random(in: 3...6)) }
        case .held:
            break
        case .fall:
            vy += 1800 * CGFloat(dt)
            y -= vy * CGFloat(dt)
            if y <= ground {
                y = ground
                vy = 0
                setMode(.happy, 1.0)
            }
        }

        x = min(max(x, minX), maxX)
        if mode != .held {
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        }
        view.needsDisplay = true
    }

    // MARK: Mouse

    func mouseDown() {
        dragStart = NSEvent.mouseLocation
        winStart = panel.frame.origin
        moved = false
    }

    func mouseDragged() {
        let p = NSEvent.mouseLocation
        let dx = p.x - dragStart.x, dy = p.y - dragStart.y
        if !moved && hypot(dx, dy) > 3 {
            moved = true
            setMode(.held, 0)
        }
        if moved {
            x = winStart.x + dx
            y = winStart.y + dy
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }

    func mouseUp() {
        if moved {
            vy = 0
            setMode(.fall, 0)
        } else {
            idleCount = 0
            setMode(.happy, 1.4)
            openClaude()
        }
    }

    func openClaude() {
        let ws = NSWorkspace.shared
        if let url = ws.urlForApplication(withBundleIdentifier: "com.anthropic.claudefordesktop") {
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            ws.openApplication(at: url, configuration: config, completionHandler: nil)
        } else if let web = URL(string: "https://claude.ai") {
            ws.open(web)
        }
    }

    // MARK: Drawing

    func rows() -> [String] {
        let open = blinking > 0 ? Sprites.eyesClosed : Sprites.eyesOpen
        switch mode {
        case .sit, .fall:
            return Sprites.cat(eyes: open, legs: Sprites.legsStand)
        case .walk:
            return Sprites.cat(eyes: open, legs: walkFrame ? Sprites.legsA : Sprites.legsB)
        case .sleep:
            return Sprites.cat(eyes: Sprites.eyesClosed, legs: Sprites.legsStand)
        case .happy, .held:
            return Sprites.cat(eyes: Sprites.eyesHappy, legs: Sprites.legsStand)
        }
    }

    func drawPixels(_ rows: [String], at origin: NSPoint, s: CGFloat, flip: Bool) {
        let w = rows.map { $0.count }.max() ?? 0
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() {
                guard let color = palette[ch] else { continue }
                let cc = flip ? (w - 1 - c) : c
                color.setFill()
                NSRect(x: origin.x + CGFloat(cc) * s, y: origin.y + CGFloat(r) * s,
                       width: s, height: s).fill()
            }
        }
    }

    func render(in bounds: NSRect) {
        NSGraphicsContext.current?.shouldAntialias = false
        let s = scale
        let sprite = rows()
        let spriteW = 18 * s
        let spriteH = CGFloat(sprite.count) * s

        var lift: CGFloat = 0
        if mode == .walk && walkFrame { lift = 2 }
        if mode == .happy {
            lift += CGFloat(abs(sin(modeClock * .pi / 0.35))) * 14
        }
        if mode == .held {
            lift += CGFloat(sin(clock * 10)) * 1.5
        }

        let ox = ((bounds.width - spriteW) / 2).rounded()
        let oy = (bounds.height - spriteH - lift).rounded()
        drawPixels(sprite, at: NSPoint(x: ox, y: oy), s: s, flip: dir > 0)

        if mode == .happy || mode == .held {
            let hs: CGFloat = 3
            let hy = oy - 6 * hs - 6 - CGFloat(modeClock * 10).truncatingRemainder(dividingBy: 8)
            drawPixels(Sprites.heart, at: NSPoint(x: (bounds.width - 7 * hs) / 2, y: hy), s: hs, flip: false)
        }

        if mode == .sleep {
            NSGraphicsContext.current?.shouldAntialias = true
            let attrs: (CGFloat) -> [NSAttributedString.Key: Any] = { size in
                [.font: NSFont.systemFont(ofSize: size, weight: .heavy),
                 .foregroundColor: NSColor.white,
                 .strokeColor: hex(0x1b1640),
                 .strokeWidth: -4.0]
            }
            for i in 0..<3 {
                let phase = (clock * 0.6 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let size = CGFloat(10 + i * 3)
                let zx = ox + spriteW - 14 + CGFloat(phase) * 18
                let zy = oy - CGFloat(phase) * 34
                NSAttributedString(string: "z", attributes: attrs(size))
                    .draw(at: NSPoint(x: zx, y: zy))
            }
        }
    }
}

// MARK: - App

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let pet = Pet()
app.run()
