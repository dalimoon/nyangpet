import AppKit
import Network
import ApplicationServices

// MARK: - Basics

func hex(_ v: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((v >> 16) & 0xff) / 255,
            green: CGFloat((v >> 8) & 0xff) / 255,
            blue: CGFloat(v & 0xff) / 255, alpha: 1)
}

let ink = hex(0x1b1640)
let claudeBundleID = "com.anthropic.claudefordesktop"
let hookPort: UInt16 = 47231

func makeLabel(_ text: String, size: CGFloat, weight: NSFont.Weight, color: NSColor) -> NSTextField {
    let l = NSTextField(labelWithString: text)
    l.font = .systemFont(ofSize: size, weight: weight)
    l.textColor = color
    l.lineBreakMode = .byTruncatingTail
    return l
}

func configureFloating(_ p: NSPanel, above: Bool) {
    p.isOpaque = false
    p.backgroundColor = .clear
    p.hasShadow = false
    p.level = above ? NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1) : .floating
    p.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
    p.hidesOnDeactivate = false
    p.appearance = NSAppearance(named: .aqua)
}

// MARK: - Characters
// 글자 지도: O 외곽선, F 털, D 그림자, L 밝은 털, E 눈, W 하이라이트, P 분홍
// S 노트북 화면, B 키보드, G 차트, T 글자, Y 느낌표

let sharedPalette: [Character: NSColor] = [
    "S": hex(0x18223f), "B": hex(0xc9d2e6), "G": hex(0x5be3a0),
    "T": hex(0xcfd8ff), "Y": hex(0xffd23f),
]

enum Shared {
    static let laptopTop = [
        "..OFSSSSSSSSFO.OFO",
        ".OFFSSSSSSSSFFOOFO",
        ".OFFSSSSSSSSFFOFFO",
        ".OFFSSSSSSSSFFFFO.",
    ]
    static let keysA = ".OLLBBBBBBBBFFOO.."
    static let keysB = ".OFFBBBBBBBBLLOO.."
    static let laptopBottom = [
        ".OFFFFFFFFFFFFO...",
        "..OOOOOOOOOOOO....",
    ]
    static let heart = [
        ".OO.OO.",
        "OPPOPPO",
        "OPPPPPO",
        ".OPPPO.",
        "..OPO..",
        "...O...",
    ]
    static let bang = ["OOO", "OYO", "OYO", "OYO", "OOO", "OYO", "OOO"]
}

struct PetCharacter {
    let id: String
    let name: String
    let palette: [Character: NSColor]
    let head: [String]
    let eyesOpen: [String]
    let eyesClosed: [String]
    let eyesHappy: [String]
    let face: [String]
    let body: [String]
    let legsStand: [String]
    let legsA: [String]
    let legsB: [String]

    func rows(_ eyes: [String], _ legs: [String]) -> [String] {
        head + eyes + face + body + legs
    }

    func laptop(_ eyes: [String], keysA: Bool) -> [String] {
        head + eyes + face + Shared.laptopTop + [keysA ? Shared.keysA : Shared.keysB] + Shared.laptopBottom
    }
}

enum Characters {
    static let cat = PetCharacter(
        id: "cat", name: "오렌지 고양이",
        palette: sharedPalette.merging([
            "O": hex(0x1b1640), "F": hex(0xf4a64a), "D": hex(0xd9822b), "L": hex(0xffe2b8),
            "E": hex(0x1b1640), "W": hex(0xffffff), "P": hex(0xff8fa3),
        ]) { $1 },
        head: [
            ".OO..........OO...",
            "OPFO........OFPO..",
            "OFFFOOOOOOOOFFFO..",
            "OFFFFFDFFDFFFFFO..",
            "OFFFFFFFFFFFFFFO..",
        ],
        eyesOpen: ["OFFWEFFFFFFWEFFO..", "OFFEEFFFFFFEEFFO.."],
        eyesClosed: ["OFFFFFFFFFFFFFFO..", "OFFEEFFFFFFEEFFO.."],
        eyesHappy: ["OFFFEFFFFFFEFFFO..", "OFFEFEFFFFEFEFFO.."],
        face: [
            "OFPPFFFOOFFFPPFO..",
            "OFFFFFOFFOFFFFFOO.",
            ".OFFFFFFFFFFFFOOFO",
        ],
        body: [
            "..OFFLLLLLLFFO.OFO",
            ".OFFFLLLLLLFFFOOFO",
            ".OFFFLLLLLLFFFOFFO",
            ".OFFFFFFFFFFFFFFO.",
        ],
        legsStand: [".OFFOOOOOOOOFFOO..", ".OLLO......OLLO...", "..OO........OO...."],
        legsA: [".OLLOOOOOOOOFFOO..", "..OO.......OLLO...", "............OO...."],
        legsB: [".OFFOOOOOOOOLLOO..", ".OLLO.......OO....", "..OO.............."]
    )

    static let pom = PetCharacter(
        id: "pom", name: "흰 포메라니안",
        palette: sharedPalette.merging([
            "O": hex(0x2a2540), "F": hex(0xffffff), "D": hex(0xe2deec), "L": hex(0xfff3df),
            "E": hex(0x2a2540), "W": hex(0xffffff), "P": hex(0xff8fa3),
        ]) { $1 },
        head: [
            "....OO....OO......",
            "..OOPFO..OFPOO....",
            ".OFFFFFOOOFFFFFO..",
            "OFDFFFFFFFFFFDFO..",
            "OFFFFFFFFFFFFFFO..",
        ],
        eyesOpen: ["OFFEEFFFFFFEEFFO..", "OFFEEFFFFFFEEFFO.."],
        eyesClosed: ["OFFFFFFFFFFFFFFO..", "OFFEEFFFFFFEEFFO.."],
        eyesHappy: ["OFFFEFFFFFFEFFFO..", "OFFEFEFFFFEFEFFO.."],
        face: [
            "OFFFFFLLLLFFFFFOO.",
            "ODFFFLLEELLFFFDOFO",
            ".OFFFFLPPLFFFFOFFO",
        ],
        body: [
            "OFFDFLLLLLLFDFFOFO",
            ".OFFFLLLLLLFFFOFFO",
            ".OFFFFLLLLFFFFOFO.",
            ".OFFFFFFFFFFFFOO..",
        ],
        legsStand: [".OFFOOOOOOOOFFO...", ".OLLO......OLLO...", "..OO........OO...."],
        legsA: [".OLLOOOOOOOOFFO...", "..OO.......OLLO...", "............OO...."],
        legsB: [".OFFOOOOOOOOLLO...", ".OLLO.......OO....", "..OO.............."]
    )

    static let all = [cat, pom]
    static func byID(_ id: String?) -> PetCharacter { all.first { $0.id == id } ?? cat }
}

// MARK: - Claude Code hooks (~/.claude/settings.json)

enum ClaudeCodeHooks {
    static let events: [(String, Int)] = [
        ("UserPromptSubmit", 5), ("PreToolUse", 5), ("PermissionRequest", 120),
        ("Notification", 5), ("Stop", 5), ("SessionEnd", 5),
    ]
    static let marker = "nyangpet-hook"
    static var dir: URL { FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".claude") }
    static var file: URL { dir.appendingPathComponent("settings.json") }
    static var hookPath: String { (Bundle.main.resourcePath ?? "") + "/nyangpet-hook" }

    static func isInstalled() -> Bool {
        guard let s = try? String(contentsOf: file, encoding: .utf8) else { return false }
        return s.contains(marker)
    }

    static func read() throws -> [String: Any] {
        guard FileManager.default.fileExists(atPath: file.path) else { return [:] }
        let data = try Data(contentsOf: file)
        if data.isEmpty { return [:] }
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NSError(domain: "nyangpet", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "settings.json 형식을 읽을 수 없어요. 파일은 건드리지 않았어요."])
        }
        return obj
    }

    static func stripped(_ hooks: [String: Any]) -> [String: Any] {
        var out: [String: Any] = [:]
        for (key, value) in hooks {
            guard let groups = value as? [[String: Any]] else { out[key] = value; continue }
            let kept = groups.filter { group in
                let handlers = group["hooks"] as? [[String: Any]] ?? []
                return !handlers.contains { ($0["command"] as? String ?? "").contains(marker) }
            }
            if !kept.isEmpty { out[key] = kept }
        }
        return out
    }

    static func write(_ root: [String: Any]) throws {
        let fm = FileManager.default
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        if fm.fileExists(atPath: file.path) {
            let backup = dir.appendingPathComponent("settings.json.nyangpet-backup")
            if !fm.fileExists(atPath: backup.path) { try fm.copyItem(at: file, to: backup) }
        }
        let data = try JSONSerialization.data(withJSONObject: root,
                                              options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        try data.write(to: file, options: .atomic)
    }

    static func install() throws {
        var root = try read()
        var hooks = stripped(root["hooks"] as? [String: Any] ?? [:])
        let quoted = "'" + hookPath.replacingOccurrences(of: "'", with: "'\\''") + "'"
        for (event, timeout) in events {
            var groups = hooks[event] as? [[String: Any]] ?? []
            groups.append(["hooks": [["type": "command", "command": "\(quoted) \(event)", "timeout": timeout]]])
            hooks[event] = groups
        }
        root["hooks"] = hooks
        try write(root)
    }

    static func uninstall() throws {
        var root = try read()
        let hooks = stripped(root["hooks"] as? [String: Any] ?? [:])
        if hooks.isEmpty { root.removeValue(forKey: "hooks") } else { root["hooks"] = hooks }
        try write(root)
    }
}

// MARK: - Local hook server (127.0.0.1 only)

final class HookServer {
    var listener: NWListener?
    let onRequest: (String, [String: Any], NWConnection) -> Void
    let onClosed: (NWConnection) -> Void

    init(onRequest: @escaping (String, [String: Any], NWConnection) -> Void,
         onClosed: @escaping (NWConnection) -> Void) {
        self.onRequest = onRequest
        self.onClosed = onClosed
    }

    func start() -> Bool {
        let params = NWParameters.tcp
        params.requiredInterfaceType = .loopback
        params.allowLocalEndpointReuse = true
        guard let port = NWEndpoint.Port(rawValue: hookPort),
              let l = try? NWListener(using: params, on: port) else { return false }
        l.newConnectionHandler = { [weak self] c in self?.accept(c) }
        l.start(queue: .main)
        listener = l
        return true
    }

    func accept(_ c: NWConnection) {
        c.stateUpdateHandler = { [weak self] state in
            switch state {
            case .failed, .cancelled: self?.onClosed(c)
            default: break
            }
        }
        c.start(queue: .main)
        read(c, Data())
    }

    func read(_ c: NWConnection, _ buffer: Data) {
        c.receive(minimumIncompleteLength: 1, maximumLength: 1 << 16) { [weak self] data, _, done, error in
            guard let self = self else { return }
            var b = buffer
            if let data = data { b.append(data) }
            if case let (path, body)? = HookServer.parse(b) {
                let event = path.hasPrefix("/hook/") ? String(path.dropFirst(6)) : ""
                let json = (try? JSONSerialization.jsonObject(with: body)) as? [String: Any] ?? [:]
                self.onRequest(event, json, c)
            } else if done || error != nil || b.count > 16_000_000 {
                c.cancel()
            } else {
                self.read(c, b)
            }
        }
    }

    static func parse(_ b: Data) -> (String, Data)? {
        guard let r = b.range(of: Data("\r\n\r\n".utf8)),
              let head = String(data: b.subdata(in: 0..<r.lowerBound), encoding: .utf8) else { return nil }
        let lines = head.components(separatedBy: "\r\n")
        let parts = lines.first?.split(separator: " ") ?? []
        guard parts.count >= 2 else { return nil }
        var length = 0
        for line in lines.dropFirst() {
            let kv = line.split(separator: ":", maxSplits: 1)
            if kv.count == 2, kv[0].lowercased() == "content-length" {
                length = Int(kv[1].trimmingCharacters(in: .whitespaces)) ?? 0
            }
        }
        let start = r.upperBound
        guard b.count >= start + length else { return nil }
        return (String(parts[1]), b.subdata(in: start..<(start + length)))
    }

    static func respond(_ c: NWConnection, _ body: String) {
        let data = Data(body.utf8)
        let head = "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: \(data.count)\r\nConnection: close\r\n\r\n"
        var out = Data(head.utf8)
        out.append(data)
        c.send(content: out, completion: .contentProcessed { _ in c.cancel() })
    }
}

// MARK: - Speech bubbles

final class KeyPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

final class BubbleView: NSView {
    var tailX: CGFloat = 0.5
    var onClick: (() -> Void)?
    var onHover: ((Bool) -> Void)?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        let body = NSRect(x: 1, y: 11, width: bounds.width - 2, height: bounds.height - 12)
        let shape = NSBezierPath(roundedRect: body, xRadius: 12, yRadius: 12)
        NSColor.white.setFill()
        shape.fill()
        ink.setStroke()
        shape.lineWidth = 2
        shape.stroke()

        let tx = max(22, min(bounds.width - 22, bounds.width * tailX))
        let tail = NSBezierPath()
        tail.move(to: NSPoint(x: tx - 8, y: 12))
        tail.line(to: NSPoint(x: tx, y: 1))
        tail.line(to: NSPoint(x: tx + 8, y: 12))
        tail.close()
        NSColor.white.setFill()
        tail.fill()
        NSRect(x: tx - 7, y: 9, width: 14, height: 4).fill()
        let edge = NSBezierPath()
        edge.move(to: NSPoint(x: tx - 8, y: 12))
        edge.line(to: NSPoint(x: tx, y: 1))
        edge.line(to: NSPoint(x: tx + 8, y: 12))
        edge.lineWidth = 2
        edge.lineJoinStyle = .round
        ink.setStroke()
        edge.stroke()
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for t in trackingAreas { removeTrackingArea(t) }
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways],
                                       owner: self, userInfo: nil))
    }

    override func mouseEntered(with event: NSEvent) { onHover?(true) }
    override func mouseExited(with event: NSEvent) { onHover?(false) }
    override func mouseDown(with event: NSEvent) { onClick?() }
}

/// 알림·승인용 말풍선 (키보드 입력 없음)
final class NoticeBubble: NSObject {
    let panel: NSPanel
    let bubble: BubbleView
    var actions: [() -> Void] = []
    var hideAt: Date?
    var dismissOnClick = true
    var isVisible: Bool { panel.isVisible }

    override init() {
        panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 250, height: 80),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        bubble = BubbleView(frame: NSRect(x: 0, y: 0, width: 250, height: 80))
        super.init()
        configureFloating(panel, above: true)
        panel.contentView = bubble
        bubble.onClick = { [weak self] in
            if self?.dismissOnClick == true { self?.hide() }
        }
    }

    func show(title: String, detail: String = "", buttons: [(String, Bool, () -> Void)] = [],
              autoHide: TimeInterval? = nil) {
        bubble.subviews.forEach { $0.removeFromSuperview() }
        actions = buttons.map { $0.2 }
        let w: CGFloat = 260
        var cursor: CGFloat = 18

        if !buttons.isEmpty {
            var bx = w - 14
            for (i, b) in buttons.enumerated().reversed() {
                let btn = NSButton(title: b.0, target: self, action: #selector(tap(_:)))
                btn.tag = i
                btn.bezelStyle = .rounded
                btn.font = .systemFont(ofSize: 12, weight: b.1 ? .semibold : .regular)
                if b.1 { btn.keyEquivalent = "\r" }
                btn.sizeToFit()
                let bw = max(56, btn.frame.width)
                btn.frame = NSRect(x: bx - bw, y: cursor - 4, width: bw, height: 30)
                bubble.addSubview(btn)
                bx -= bw + 4
            }
            cursor += 32
        }

        if !detail.isEmpty {
            let d = NSTextField(wrappingLabelWithString: detail)
            d.font = .systemFont(ofSize: 12)
            d.textColor = hex(0x5a5670)
            d.maximumNumberOfLines = 3
            d.lineBreakMode = .byTruncatingTail
            d.cell?.truncatesLastVisibleLine = true
            let size = d.cell?.cellSize(forBounds: NSRect(x: 0, y: 0, width: w - 30, height: 1000)) ?? .zero
            let dh = min(ceil(size.height), 46)
            d.frame = NSRect(x: 15, y: cursor, width: w - 30, height: dh)
            bubble.addSubview(d)
            cursor += dh + 3
        }

        let t = makeLabel(title, size: 13, weight: .bold, color: ink)
        t.frame = NSRect(x: 15, y: cursor, width: w - 30, height: 18)
        bubble.addSubview(t)
        cursor += 18 + 10

        let size = NSSize(width: w, height: cursor)
        panel.setContentSize(size)
        bubble.frame = NSRect(origin: .zero, size: size)
        dismissOnClick = buttons.isEmpty
        hideAt = autoHide.map { Date().addingTimeInterval($0) }
        bubble.needsDisplay = true
        panel.orderFrontRegardless()
    }

    @objc func tap(_ sender: NSButton) {
        if sender.tag < actions.count { actions[sender.tag]() }
    }

    func hide() {
        panel.orderOut(nil)
        hideAt = nil
    }
}

/// 마우스를 올리면 뜨는 입력 말풍선
final class ChatBubble: NSObject, NSTextFieldDelegate, NSWindowDelegate {
    let panel: KeyPanel
    let bubble: BubbleView
    let field: NSTextField
    var hovering = false
    var onSend: ((String) -> Void)?
    var isVisible: Bool { panel.isVisible }
    var text: String { field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines) }

    override init() {
        let size = NSSize(width: 280, height: 98)
        panel = KeyPanel(contentRect: NSRect(origin: .zero, size: size),
                         styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        bubble = BubbleView(frame: NSRect(origin: .zero, size: size))
        field = NSTextField(frame: NSRect(x: 14, y: 22, width: size.width - 28 - 66, height: 26))
        super.init()
        configureFloating(panel, above: true)
        panel.contentView = bubble
        panel.delegate = self

        let title = makeLabel("Claude에게 말 걸기", size: 12, weight: .semibold, color: ink)
        title.frame = NSRect(x: 16, y: 60, width: size.width - 32, height: 18)
        bubble.addSubview(title)

        field.placeholderString = "적고 엔터를 누르면 새 채팅으로 보내요"
        field.font = .systemFont(ofSize: 13)
        field.isBezeled = true
        field.bezelStyle = .roundedBezel
        field.textColor = ink
        field.delegate = self
        field.target = self
        field.action = #selector(send)
        (field.cell as? NSTextFieldCell)?.sendsActionOnEndEditing = false
        bubble.addSubview(field)

        let btn = NSButton(title: "보내기", target: self, action: #selector(send))
        btn.bezelStyle = .rounded
        btn.frame = NSRect(x: size.width - 14 - 62, y: 20, width: 62, height: 30)
        bubble.addSubview(btn)

        bubble.onHover = { [weak self] h in self?.hovering = h }
    }

    func show() {
        field.stringValue = ""
        panel.orderFrontRegardless()
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(field)
    }

    func hide() {
        panel.orderOut(nil)
        hovering = false
    }

    @objc func send() {
        let t = text
        guard !t.isEmpty else { return }
        hide()
        onSend?(t)
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        if commandSelector == #selector(NSResponder.cancelOperation(_:)) {
            hide()
            return true
        }
        return false
    }

    func windowDidResignKey(_ notification: Notification) {
        if text.isEmpty { hide() }
    }
}

// MARK: - Pet view

final class PetView: NSView {
    weak var pet: Pet?
    override var isFlipped: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func draw(_ dirtyRect: NSRect) { pet?.render(in: bounds) }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for t in trackingAreas { removeTrackingArea(t) }
        let r = NSRect(x: 16, y: bounds.height - 76, width: bounds.width - 32, height: 76)
        addTrackingArea(NSTrackingArea(rect: r, options: [.mouseEnteredAndExited, .activeAlways],
                                       owner: self, userInfo: nil))
    }

    override func mouseEntered(with event: NSEvent) { pet?.hoverChanged(true) }
    override func mouseExited(with event: NSEvent) { pet?.hoverChanged(false) }
    override func mouseDown(with event: NSEvent) { pet?.mouseDown() }
    override func mouseDragged(with event: NSEvent) { pet?.mouseDragged() }
    override func mouseUp(with event: NSEvent) { pet?.mouseUp() }
    override func rightMouseDown(with event: NSEvent) {
        if let menu = pet?.menu { NSMenu.popUpContextMenu(menu, with: event, for: self) }
    }
}

// MARK: - Pet

enum Mode { case sit, walk, sleep, happy, held, fall }
enum Activity { case none, typing, working, celebrate, alert }
enum Visual { case held, fall, happy, alert, celebrate, working, typing, sit, walk, sleep }

struct PermissionItem {
    let conn: NWConnection
    let tool: String
    let detail: String
    let folder: String
    let created: Date
}

final class Pet: NSObject, NSMenuDelegate {
    let s: CGFloat = 4
    let winSize = NSSize(width: 110, height: 130)

    let panel: NSPanel
    let view: PetView
    let chat: ChatBubble
    let notice: NoticeBubble
    var character: PetCharacter

    var statusItem: NSStatusItem!
    var menu: NSMenu!
    var characterMenu: NSMenu!
    var codeItem: NSMenuItem!
    var axItem: NSMenuItem!

    // wandering
    var mode: Mode = .sit
    var modeTime = 3.0
    var dir: CGFloat = 1
    var x: CGFloat = 0
    var y: CGFloat = 0
    var vy: CGFloat = 0
    var clock = 0.0
    var modeClock = 0.0
    var walkFrame = false
    var frameTimer = 0.0
    var blinkIn = 3.0
    var blinking = 0.0
    var idleCount = 0
    var lift: CGFloat = 0

    // mouse
    var dragStart = NSPoint.zero
    var winStart = NSPoint.zero
    var moved = false
    var petHover = false
    var hoverSince: Date?
    var chatAwaySince: Date?

    // Claude
    var activity: Activity = .none
    var workingSessions: [String: Date] = [:]
    var celebrateUntil = Date.distantPast
    var alertUntil = Date.distantPast
    var permissions: [PermissionItem] = []
    var server: HookServer?

    var lastTick = Date()

    override init() {
        panel = NSPanel(contentRect: NSRect(origin: .zero, size: winSize),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        view = PetView(frame: NSRect(origin: .zero, size: winSize))
        chat = ChatBubble()
        notice = NoticeBubble()
        character = Characters.byID(UserDefaults.standard.string(forKey: "character"))
        super.init()

        configureFloating(panel, above: false)
        view.pet = self
        panel.contentView = view

        let vf = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        x = vf.midX - winSize.width / 2
        y = vf.minY
        panel.setFrameOrigin(NSPoint(x: x, y: y))
        panel.orderFrontRegardless()

        chat.onSend = { [weak self] text in self?.sendToClaude(text) }
        setupMenu()

        let srv = HookServer(
            onRequest: { [weak self] event, json, conn in self?.handleHook(event, json, conn) },
            onClosed: { [weak self] conn in self?.connectionClosed(conn) })
        if srv.start() { server = srv }

        let timer = Timer(timeInterval: 1.0 / 30.0, target: self, selector: #selector(tick),
                          userInfo: nil, repeats: true)
        RunLoop.main.add(timer, forMode: .common)
    }

    // MARK: Menu

    func setupMenu() {
        menu = NSMenu()
        menu.delegate = self
        func item(_ title: String, _ sel: Selector, _ key: String = "") -> NSMenuItem {
            let i = NSMenuItem(title: title, action: sel, keyEquivalent: key)
            i.target = self
            return i
        }
        menu.addItem(item("Claude 열기", #selector(menuOpenClaude)))
        menu.addItem(item("Claude에게 말 걸기…", #selector(menuChat)))
        menu.addItem(.separator())

        let charItem = NSMenuItem(title: "캐릭터", action: nil, keyEquivalent: "")
        characterMenu = NSMenu()
        for c in Characters.all {
            let i = item(c.name, #selector(menuCharacter(_:)))
            i.representedObject = c.id
            characterMenu.addItem(i)
        }
        charItem.submenu = characterMenu
        menu.addItem(charItem)
        menu.addItem(.separator())

        codeItem = item("Claude Code 연결", #selector(menuToggleCode))
        menu.addItem(codeItem)
        axItem = item("말풍선 자동 전송 켜기", #selector(menuAccessibility))
        menu.addItem(axItem)
        menu.addItem(.separator())

        menu.addItem(item("산책하기", #selector(menuWalk)))
        menu.addItem(item("앉기", #selector(menuSit)))
        menu.addItem(item("재우기", #selector(menuSleep)))
        menu.addItem(item("쓰다듬기", #selector(menuPet)))
        menu.addItem(item("화면 가운데로 부르기", #selector(menuCall)))
        menu.addItem(.separator())
        menu.addItem(item("냥펫 종료", #selector(menuQuit), "q"))

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "🐾"
        statusItem.menu = menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        for i in characterMenu.items {
            i.state = (i.representedObject as? String) == character.id ? .on : .off
        }
        codeItem.state = ClaudeCodeHooks.isInstalled() ? .on : .off
        axItem.state = AXIsProcessTrusted() ? .on : .off
    }

    @objc func menuOpenClaude() { setMode(.happy, 1.4); openClaude() }
    @objc func menuChat() { showChat() }
    @objc func menuWalk() { startWalk() }
    @objc func menuSit() { setMode(.sit, Double.random(in: 4...8)) }
    @objc func menuSleep() { setMode(.sleep, Double.random(in: 30...60)) }
    @objc func menuPet() { setMode(.happy, 1.4) }
    @objc func menuQuit() { NSApp.terminate(nil) }

    @objc func menuCall() {
        let vf = screenFrame()
        x = vf.midX - winSize.width / 2
        y = vf.minY
        setMode(.happy, 1.4)
    }

    @objc func menuCharacter(_ sender: NSMenuItem) {
        character = Characters.byID(sender.representedObject as? String)
        UserDefaults.standard.set(character.id, forKey: "character")
        setMode(.happy, 1.4)
    }

    @objc func menuToggleCode() {
        NSApp.activate(ignoringOtherApps: true)
        let installed = ClaudeCodeHooks.isInstalled()
        let alert = NSAlert()
        if installed {
            alert.messageText = "Claude Code 연결을 해제할까요?"
            alert.informativeText = "~/.claude/settings.json에서 냥펫이 넣은 훅만 지워요."
            alert.addButton(withTitle: "해제")
        } else {
            alert.messageText = "Claude Code와 연결할까요?"
            alert.informativeText = """
            ~/.claude/settings.json에 냥펫 훅을 추가해요. 원래 파일은 settings.json.nyangpet-backup으로 한 번 백업해 둬요.

            연결하면 Claude Code가 작업 중일 때, 다 끝났을 때, 승인이 필요할 때 냥펫이 알려줘요. 바로 반영되지 않으면 Claude Code를 다시 시작해 주세요.
            """
            alert.addButton(withTitle: "연결")
        }
        alert.addButton(withTitle: "취소")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        do {
            if installed { try ClaudeCodeHooks.uninstall() } else { try ClaudeCodeHooks.install() }
            notice.show(title: installed ? "연결을 해제했어요" : "Claude Code와 연결됐어요!", autoHide: 4)
            setMode(.happy, 1.4)
        } catch {
            let a = NSAlert()
            a.messageText = "설정 파일을 바꾸지 못했어요"
            a.informativeText = error.localizedDescription
            a.runModal()
        }
    }

    @objc func menuAccessibility() {
        if AXIsProcessTrusted() {
            notice.show(title: "자동 전송이 켜져 있어요", detail: "끄려면 시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용에서 냥펫을 꺼 주세요.", autoHide: 6)
        } else {
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(opts)
        }
    }

    // MARK: Claude desktop

    func openClaude() {
        let ws = NSWorkspace.shared
        if let url = ws.urlForApplication(withBundleIdentifier: claudeBundleID) {
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            ws.openApplication(at: url, configuration: config, completionHandler: nil)
        } else if let web = URL(string: "https://claude.ai") {
            ws.open(web)
        }
    }

    func sendToClaude(_ text: String) {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&+=?#")
        guard let q = text.addingPercentEncoding(withAllowedCharacters: allowed) else { return }
        let ws = NSWorkspace.shared
        setMode(.happy, 1.4)
        guard ws.urlForApplication(withBundleIdentifier: claudeBundleID) != nil,
              let url = URL(string: "claude://claude.ai/new?q=\(q)") else {
            if let web = URL(string: "https://claude.ai/new?q=\(q)") { ws.open(web) }
            return
        }
        ws.open(url)
        if AXIsProcessTrusted() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
                self?.pressReturnInClaude(attempt: 0)
            }
        } else {
            notice.show(title: "입력창에 넣어뒀어요",
                        detail: "Claude에서 보내기를 눌러 주세요. 자동으로 보내려면 🐾 메뉴 → 말풍선 자동 전송 켜기",
                        autoHide: 7)
        }
    }

    func pressReturnInClaude(attempt: Int) {
        let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        guard front == claudeBundleID else {
            if attempt < 4 {
                NSRunningApplication.runningApplications(withBundleIdentifier: claudeBundleID).first?
                    .activate(options: [])
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.pressReturnInClaude(attempt: attempt + 1)
                }
            } else {
                notice.show(title: "입력창에 넣어뒀어요", detail: "Claude 창을 찾지 못해서 보내기는 직접 눌러 주세요.", autoHide: 6)
            }
            return
        }
        let src = CGEventSource(stateID: .hidSystemState)
        CGEvent(keyboardEventSource: src, virtualKey: 0x24, keyDown: true)?.post(tap: .cghidEventTap)
        CGEvent(keyboardEventSource: src, virtualKey: 0x24, keyDown: false)?.post(tap: .cghidEventTap)
        notice.show(title: "Claude에 보냈어요!", autoHide: 3)
    }

    // MARK: Claude Code hooks

    func handleHook(_ event: String, _ j: [String: Any], _ conn: NWConnection) {
        let sid = j["session_id"] as? String ?? "default"
        let folder = (j["cwd"] as? String).map { ($0 as NSString).lastPathComponent } ?? ""
        switch event {
        case "UserPromptSubmit", "PreToolUse":
            workingSessions[sid] = Date()
            HookServer.respond(conn, "")
        case "Stop":
            workingSessions[sid] = nil
            HookServer.respond(conn, "")
            let last = (j["last_assistant_message"] as? String ?? "")
                .replacingOccurrences(of: "\n", with: " ")
            let detail = [folder, String(last.prefix(80))].filter { !$0.isEmpty }.joined(separator: " · ")
            celebrateUntil = Date().addingTimeInterval(6)
            if permissions.isEmpty {
                notice.show(title: "다 됐어요!", detail: detail, autoHide: 12)
            }
            NSSound(named: NSSound.Name("Glass"))?.play()
        case "SessionEnd":
            workingSessions[sid] = nil
            HookServer.respond(conn, "")
        case "Notification":
            HookServer.respond(conn, "")
            let type = j["notification_type"] as? String ?? ""
            if type == "permission_prompt" || type.hasPrefix("auth") || !permissions.isEmpty { return }
            let message = j["message"] as? String ?? "확인이 필요해요"
            alertUntil = Date().addingTimeInterval(8)
            notice.show(title: "불렀어요!", detail: [folder, message].filter { !$0.isEmpty }.joined(separator: " · "),
                        autoHide: 12)
            NSSound(named: NSSound.Name("Ping"))?.play()
        case "PermissionRequest":
            let tool = j["tool_name"] as? String ?? "도구"
            let input = j["tool_input"] as? [String: Any] ?? [:]
            let detail = (input["command"] ?? input["file_path"] ?? input["url"]
                          ?? input["description"] ?? input["pattern"]) as? String ?? ""
            permissions.append(PermissionItem(conn: conn, tool: tool, detail: detail, folder: folder, created: Date()))
            if permissions.count == 1 { showPermission() }
            NSSound(named: NSSound.Name("Ping"))?.play()
        default:
            HookServer.respond(conn, "")
        }
    }

    func showPermission() {
        guard let p = permissions.first else { return }
        chat.hide()
        if mode == .sleep || mode == .walk { setMode(.sit, 4) }
        let lead = p.folder.isEmpty ? p.tool : "\(p.folder) · \(p.tool)"
        let more = permissions.count > 1 ? " (+\(permissions.count - 1))" : ""
        notice.show(title: "승인해 줄까요?\(more)",
                    detail: p.detail.isEmpty ? lead : "\(lead)\n\(p.detail)",
                    buttons: [("터미널에서", false, { [weak self] in self?.resolvePermission(nil) }),
                              ("거절", false, { [weak self] in self?.resolvePermission("deny") }),
                              ("허용", true, { [weak self] in self?.resolvePermission("allow") })])
    }

    func resolvePermission(_ behavior: String?) {
        guard !permissions.isEmpty else { return }
        let p = permissions.removeFirst()
        var body = ""
        if behavior == "allow" {
            body = #"{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"allow"}}}"#
        } else if behavior == "deny" {
            body = #"{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"deny","message":"사용자가 냥펫에서 거절했어요."}}}"#
        }
        HookServer.respond(p.conn, body)
        if behavior != nil { setMode(.happy, 1.2) }
        if permissions.isEmpty { notice.hide() } else { showPermission() }
    }

    func connectionClosed(_ conn: NWConnection) {
        guard let i = permissions.firstIndex(where: { $0.conn === conn }) else { return }
        permissions.remove(at: i)
        if i == 0 {
            if permissions.isEmpty { notice.hide() } else { showPermission() }
        }
    }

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

    func hoverChanged(_ h: Bool) {
        petHover = h
        hoverSince = h ? Date() : nil
    }

    func showChat() {
        guard permissions.isEmpty else { return }
        if notice.isVisible { notice.hide() }
        if mode == .walk || mode == .sleep { setMode(.sit, 6) }
        chatAwaySince = nil
        chat.show()
        placeBubbles()
    }

    func computeActivity(_ now: Date) -> Activity {
        if !permissions.isEmpty || now < alertUntil { return .alert }
        if now < celebrateUntil { return .celebrate }
        if !workingSessions.isEmpty { return .working }
        let frontIsClaude = NSWorkspace.shared.frontmostApplication?.bundleIdentifier == claudeBundleID
        if frontIsClaude {
            let idle = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)
            if idle < 1.5 { return .typing }
        }
        return .none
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

        // Claude 상태
        workingSessions = workingSessions.filter { now.timeIntervalSince($0.value) < 900 }
        if let p = permissions.first, now.timeIntervalSince(p.created) > 100 { resolvePermission(nil) }
        let newActivity = computeActivity(now)
        if newActivity != activity {
            if newActivity != .none && (mode == .walk || mode == .sleep) { setMode(.sit, 4) }
            if newActivity == .none && activity != .none && mode == .sit { modeTime = Double.random(in: 3...6) }
            activity = newActivity
        }

        // 눈 깜빡임과 프레임
        if blinking > 0 { blinking -= dt }
        blinkIn -= dt
        if blinkIn <= 0 { blinking = 0.15; blinkIn = Double.random(in: 2...5) }
        frameTimer += dt
        let frameInterval: Double
        switch activity {
        case .typing: frameInterval = 0.11
        case .working: frameInterval = 0.22
        case .celebrate: frameInterval = 0.15
        default: frameInterval = 0.18
        }
        if frameTimer > frameInterval { frameTimer = 0; walkFrame.toggle() }

        // 움직임
        switch mode {
        case .held:
            break
        case .fall:
            vy += 1800 * CGFloat(dt)
            y -= vy * CGFloat(dt)
            if y <= ground { y = ground; vy = 0; setMode(.happy, 1.0) }
        case .happy:
            y = ground
            modeTime -= dt
            if modeTime <= 0 { idleCount = 0; setMode(.sit, Double.random(in: 3...6)) }
        case _ where activity != .none || chat.isVisible:
            y = ground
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
            modeTime -= dt
            if modeTime <= 0 { setMode(.sit, Double.random(in: 3...7)) }
        case .sleep:
            y = ground
            modeTime -= dt
            if modeTime <= 0 { setMode(.sit, Double.random(in: 3...6)) }
        }

        x = min(max(x, minX), maxX)
        if mode != .held { panel.setFrameOrigin(NSPoint(x: x, y: y)) }

        // 말풍선
        if petHover, let since = hoverSince, now.timeIntervalSince(since) > 0.45,
           !chat.isVisible, mode != .held, permissions.isEmpty {
            showChat()
        }
        if chat.isVisible {
            if !petHover && !chat.hovering && chat.text.isEmpty {
                if chatAwaySince == nil { chatAwaySince = now }
                else if let away = chatAwaySince, now.timeIntervalSince(away) > 1.5 { chat.hide() }
            } else {
                chatAwaySince = nil
            }
        }
        if let hideAt = notice.hideAt, now > hideAt { notice.hide() }
        placeBubbles()

        view.needsDisplay = true
    }

    func placeBubbles() {
        let vf = screenFrame()
        let center = x + winSize.width / 2
        for (p, b) in [(chat.panel as NSPanel, chat.bubble), (notice.panel, notice.bubble)] where p.isVisible {
            let size = p.frame.size
            let bx = min(max(center - size.width / 2, vf.minX + 4), vf.maxX - size.width - 4)
            p.setFrameOrigin(NSPoint(x: bx, y: y + 74))
            let tail = (center - bx) / size.width
            if abs(b.tailX - tail) > 0.002 { b.tailX = tail; b.needsDisplay = true }
        }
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
            chat.hide()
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
            hoverSince = nil
            chat.hide()
            setMode(.happy, 1.4)
            openClaude()
        }
    }

    // MARK: Drawing

    func visual() -> Visual {
        switch mode {
        case .held: return .held
        case .fall: return .fall
        case .happy: return .happy
        default: break
        }
        switch activity {
        case .alert: return .alert
        case .celebrate: return .celebrate
        case .working: return .working
        case .typing: return .typing
        case .none: break
        }
        switch mode {
        case .walk: return .walk
        case .sleep: return .sleep
        default: return .sit
        }
    }

    func drawPixels(_ rows: [String], at o: NSPoint, s: CGFloat, flip: Bool, width: Int = 18) {
        let pal = character.palette
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() {
                guard let color = pal[ch] else { continue }
                let cc = flip ? (width - 1 - c) : c
                color.setFill()
                NSRect(x: o.x + CGFloat(cc) * s, y: o.y + CGFloat(r) * s, width: s, height: s).fill()
            }
        }
    }

    func drawOverlay(_ pts: [(Int, Int, Character)], at o: NSPoint, flip: Bool) {
        for (c, r, ch) in pts {
            guard let color = character.palette[ch] else { continue }
            let cc = flip ? (17 - c) : c
            color.setFill()
            NSRect(x: o.x + CGFloat(cc) * s, y: o.y + CGFloat(r) * s, width: s, height: s).fill()
        }
    }

    func chartPixels() -> [(Int, Int, Character)] {
        var out: [(Int, Int, Character)] = []
        for col in 0..<8 {
            let h = 1 + Int((sin(Double(col) * 0.9 - clock * 4) + 1) * 1.5)
            for k in 0..<min(h, 4) { out.append((4 + col, 13 - k, "G")) }
        }
        return out
    }

    func textPixels() -> [(Int, Int, Character)] {
        var out: [(Int, Int, Character)] = []
        for i in 0..<6 { out.append((4 + i, 10, "T")) }
        let n = Int(clock * 10) % 9
        for i in 0..<n { out.append((4 + i, 12, "T")) }
        return out
    }

    func render(in bounds: NSRect) {
        NSGraphicsContext.current?.shouldAntialias = false
        let c = character
        let eyes = blinking > 0 ? c.eyesClosed : c.eyesOpen
        var rows: [String]
        var lift: CGFloat = 0
        var overlay: [(Int, Int, Character)] = []
        var showHeart = false, showBang = false, showDots = false, showZ = false
        var flip = dir > 0

        switch visual() {
        case .held:
            rows = c.rows(c.eyesHappy, c.legsStand)
            lift = CGFloat(sin(clock * 10)) * 1.5
            showHeart = true
        case .fall:
            rows = c.rows(eyes, c.legsStand)
        case .happy:
            rows = c.rows(c.eyesHappy, c.legsStand)
            lift = CGFloat(abs(sin(modeClock * .pi / 0.35))) * 14
            showHeart = true
        case .alert:
            rows = c.rows(eyes, c.legsStand)
            lift = CGFloat(abs(sin(clock * 7))) * 8
            showBang = true
        case .celebrate:
            rows = c.rows(c.eyesHappy, walkFrame ? c.legsA : c.legsB)
            lift = CGFloat(abs(sin(clock * 8))) * 10
            showHeart = true
        case .working:
            rows = c.laptop(eyes, keysA: walkFrame)
            overlay = chartPixels()
            showDots = true
            flip = false
        case .typing:
            rows = c.laptop(eyes, keysA: walkFrame)
            overlay = textPixels()
            flip = false
        case .sit:
            rows = c.rows(eyes, c.legsStand)
        case .walk:
            rows = c.rows(eyes, walkFrame ? c.legsA : c.legsB)
            lift = walkFrame ? 2 : 0
        case .sleep:
            rows = c.rows(c.eyesClosed, c.legsStand)
            showZ = true
        }
        self.lift = lift

        let spriteW = 18 * s
        let spriteH = CGFloat(rows.count) * s
        let ox = ((bounds.width - spriteW) / 2).rounded()
        let oy = (bounds.height - spriteH - lift).rounded()
        let origin = NSPoint(x: ox, y: oy)
        drawPixels(rows, at: origin, s: s, flip: flip)
        drawOverlay(overlay, at: origin, flip: flip)

        if showHeart {
            let hs: CGFloat = 3
            let hy = oy - 6 * hs - 6 - CGFloat(modeClock * 10).truncatingRemainder(dividingBy: 8)
            drawPixels(Shared.heart, at: NSPoint(x: (bounds.width - 7 * hs) / 2, y: hy), s: hs, flip: false, width: 7)
        }
        if showBang {
            let bs: CGFloat = 3
            drawPixels(Shared.bang, at: NSPoint(x: (bounds.width - 3 * bs) / 2, y: oy - 7 * bs - 6),
                       s: bs, flip: false, width: 3)
        }
        if showDots {
            for i in 0..<3 {
                let on = Int(clock * 3) % 3 == i
                (on ? ink : ink.withAlphaComponent(0.3)).setFill()
                NSRect(x: bounds.width / 2 - 14 + CGFloat(i) * 11, y: oy - 12, width: 5, height: 5).fill()
            }
        }
        if showZ {
            NSGraphicsContext.current?.shouldAntialias = true
            for i in 0..<3 {
                let phase = (clock * 0.6 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont.systemFont(ofSize: CGFloat(10 + i * 3), weight: .heavy),
                    .foregroundColor: NSColor.white,
                    .strokeColor: ink,
                    .strokeWidth: -4.0,
                ]
                NSAttributedString(string: "z", attributes: attrs)
                    .draw(at: NSPoint(x: ox + spriteW - 14 + CGFloat(phase) * 18, y: oy - CGFloat(phase) * 34))
            }
        }
    }
}

// MARK: - App

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let pet = Pet()
app.run()
