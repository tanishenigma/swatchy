import AppKit
import Carbon.HIToolbox
import SwiftUI

// MARK: - Settings

enum Key {
    static let format = "format", shortcut = "shortcut", menuBar = "showMenuBar"
    static let customKey = "customKey", customMods = "customMods", customLabel = "customLabel"
    static let history = "history", historySize = "historySize", sound = "playSound"
    static let crosshair = "crosshairMode"
}

enum ColorFormat: String, CaseIterable, Identifiable {
    case hex = "HEX  #FF8800", hexLower = "hex  #ff8800", hexBare = "HEX  FF8800"
    case rgb = "rgb(255, 136, 0)", rgba = "rgba(255, 136, 0, 1)", hsl = "hsl(32, 100%, 50%)"
    case swiftUI = "SwiftUI Color", nsColor = "NSColor", uiColor = "UIColor", flutter = "Flutter Color"
    var id: String { rawValue }

    func string(_ hex: String) -> String {
        let v = Int(hex, radix: 16) ?? 0
        let r = (v >> 16) & 255, g = (v >> 8) & 255, b = v & 255
        let fr = Double(r) / 255, fg = Double(g) / 255, fb = Double(b) / 255
        let f = { (x: Double) in String(format: "%.3f", x) }
        switch self {
        case .hex: return "#" + hex.uppercased()
        case .hexLower: return "#" + hex.lowercased()
        case .hexBare: return hex.uppercased()
        case .rgb: return "rgb(\(r), \(g), \(b))"
        case .rgba: return "rgba(\(r), \(g), \(b), 1)"
        case .hsl:
            let mx = max(fr, fg, fb), mn = min(fr, fg, fb), l = (mx + mn) / 2, d = mx - mn
            var h = 0.0, s = 0.0
            if d > 0 {
                s = d / (1 - abs(2 * l - 1))
                if mx == fr { h = ((fg - fb) / d).truncatingRemainder(dividingBy: 6) }
                else if mx == fg { h = (fb - fr) / d + 2 } else { h = (fr - fg) / d + 4 }
                h *= 60; if h < 0 { h += 360 }
            }
            return "hsl(\(Int(h.rounded())), \(Int((s * 100).rounded()))%, \(Int((l * 100).rounded()))%)"
        case .swiftUI: return "Color(red: \(f(fr)), green: \(f(fg)), blue: \(f(fb)))"
        case .nsColor: return "NSColor(srgbRed: \(f(fr)), green: \(f(fg)), blue: \(f(fb)), alpha: 1)"
        case .uiColor: return "UIColor(red: \(f(fr)), green: \(f(fg)), blue: \(f(fb)), alpha: 1)"
        case .flutter: return "Color(0xFF\(hex.uppercased()))"
        }
    }
}

struct Shortcut: Identifiable {
    let id: String, keyCode: UInt32, mods: UInt32
    static let all: [Shortcut] = [
        .init(id: "None", keyCode: 0, mods: 0),
        .init(id: "⌃⌥C", keyCode: UInt32(kVK_ANSI_C), mods: UInt32(controlKey | optionKey)),
        .init(id: "⌘⇧C", keyCode: UInt32(kVK_ANSI_C), mods: UInt32(cmdKey | shiftKey)),
        .init(id: "⌘⇧P", keyCode: UInt32(kVK_ANSI_P), mods: UInt32(cmdKey | shiftKey)),
        .init(id: "⌃⌘P", keyCode: UInt32(kVK_ANSI_P), mods: UInt32(controlKey | cmdKey)),
        .init(id: "⌥⇧X", keyCode: UInt32(kVK_ANSI_X), mods: UInt32(optionKey | shiftKey)),
        .init(id: "⌃⌥⌘K", keyCode: UInt32(kVK_ANSI_K), mods: UInt32(controlKey | optionKey | cmdKey)),
    ]
    static let customID = "Custom…"
    static func named(_ n: String) -> Shortcut {
        if n == customID {
            let d = UserDefaults.standard
            return .init(id: d.string(forKey: Key.customLabel) ?? "", keyCode: UInt32(d.integer(forKey: Key.customKey)),
                         mods: UInt32(d.integer(forKey: Key.customMods)))
        }
        return all.first { $0.id == n } ?? all[1]
    }

    // Converts a key press into Carbon mods + a display label like "⌃⌥⌘K".
    static func from(_ e: NSEvent) -> Shortcut? {
        let f = e.modifierFlags
        var mods = 0, label = ""
        if f.contains(.control) { mods |= controlKey; label += "⌃" }
        if f.contains(.option) { mods |= optionKey; label += "⌥" }
        if f.contains(.shift) { mods |= shiftKey; label += "⇧" }
        if f.contains(.command) { mods |= cmdKey; label += "⌘" }
        // F-key codes are not contiguous (kVK_F1 = 122 > kVK_F20 = 90), so list them explicitly.
        let fKeys: Set<Int> = [kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9, kVK_F10,
                               kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15, kVK_F16, kVK_F17, kVK_F18, kVK_F19, kVK_F20]
        let isFKey = fKeys.contains(Int(e.keyCode))
        guard mods & (controlKey | optionKey | cmdKey) != 0 || isFKey else { return nil }
        return .init(id: label + keyName(e), keyCode: UInt32(e.keyCode), mods: UInt32(mods))
    }

    static func keyName(_ e: NSEvent) -> String {
        let special: [Int: String] = [kVK_Space: "Space", kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫",
            kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
            kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6",
            kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12"]
        return special[Int(e.keyCode)] ?? (e.charactersIgnoringModifiers ?? "?").uppercased()
    }
}

func nsColor(_ hex: String) -> NSColor {
    let v = Int(hex, radix: 16) ?? 0
    return NSColor(srgbRed: CGFloat((v >> 16) & 255) / 255, green: CGFloat((v >> 8) & 255) / 255,
                   blue: CGFloat(v & 255) / 255, alpha: 1)
}

// MARK: - Settings UI

struct SettingsView: View {
    @AppStorage(Key.format) var format = ColorFormat.hex.rawValue
    @AppStorage(Key.shortcut) var shortcut = "⌃⌥C"
    @AppStorage(Key.menuBar) var menuBar = true
    @AppStorage(Key.historySize) var historySize = 10
    @AppStorage(Key.sound) var sound = true
    @AppStorage(Key.crosshair) var crosshair = false
    @AppStorage(Key.history) var history = ""
    @AppStorage(Key.customLabel) var customLabel = ""
    @State var recording = false
    @State var monitor: Any?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button { AppDelegate.shared.pick() } label: {
                Label("Pick Color", systemImage: "eyedropper").frame(maxWidth: .infinity)
            }.controlSize(.large).keyboardShortcut(.defaultAction)

            Form {
                Picker("Copy as", selection: $format) {
                    ForEach(ColorFormat.allCases) { Text($0.rawValue).tag($0.rawValue) }
                }
                Picker("Global shortcut", selection: $shortcut) {
                    ForEach(Shortcut.all) { Text($0.id).tag($0.id) }
                    Text(customLabel.isEmpty ? Shortcut.customID : "Custom: \(customLabel)").tag(Shortcut.customID)
                }
                .onChange(of: shortcut) { v in if v == Shortcut.customID && customLabel.isEmpty { startRecording() } }
                if shortcut == Shortcut.customID {
                    HStack {
                        Text(recording ? "Press keys… (Esc cancels)" : (customLabel.isEmpty ? "Not set" : customLabel))
                            .foregroundStyle(recording ? .orange : .primary).monospaced()
                        Spacer()
                        Button(recording ? "Cancel" : "Record Shortcut") { recording ? stopRecording() : startRecording() }
                    }
                }
                Stepper("History size: \(historySize)", value: $historySize, in: 1...30)
                Toggle("Show in menu bar (hides Dock icon)", isOn: $menuBar)
                Toggle("Play sound on copy", isOn: $sound)
                Picker("Picker style", selection: $crosshair) {
                    Text("Zoom loupe").tag(false)
                    Text("Crosshair +").tag(true)
                }.pickerStyle(.segmented)
                if crosshair {
                    Text("Crosshair needs Screen Recording permission.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }

            let picks = history.split(separator: ",").map(String.init)
            if !picks.isEmpty {
                Text("Recent").font(.caption).foregroundStyle(.secondary)
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(28)), count: 10), spacing: 6) {
                    ForEach(picks, id: \.self) { h in
                        RoundedRectangle(cornerRadius: 5).fill(Color(nsColor: nsColor(h)))
                            .frame(width: 28, height: 28)
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(.secondary.opacity(0.4)))
                            .help("#" + h).onTapGesture { AppDelegate.shared.copy(h) }
                    }
                }
            }
        }
        .padding(20).frame(width: 380)
        .onDisappear { stopRecording() }
    }

    func startRecording() {
        stopRecording()
        recording = true
        AppDelegate.shared.suspendHotKey()  // so the current combo can be re-recorded
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { e in
            if e.keyCode == UInt16(kVK_Escape) { stopRecording(); return nil }
            guard let s = Shortcut.from(e) else { NSSound.beep(); return nil }
            let d = UserDefaults.standard
            d.set(Int(s.keyCode), forKey: Key.customKey)
            d.set(Int(s.mods), forKey: Key.customMods)
            d.set(s.id, forKey: Key.customLabel)
            stopRecording()
            return nil
        }
    }

    func stopRecording() {
        if let m = monitor { NSEvent.removeMonitor(m) }
        monitor = nil
        if recording { recording = false; AppDelegate.shared.resumeHotKey() }
    }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static let shared = AppDelegate()
    let d = UserDefaults.standard
    var statusItem: NSStatusItem?
    var window: NSWindow?
    var hotKey: EventHotKeyRef?
    var appliedShortcut = "", appliedMenuBar: Bool?

    var history: [String] {
        get { (d.string(forKey: Key.history) ?? "").split(separator: ",").map(String.init) }
        set { d.set(newValue.joined(separator: ","), forKey: Key.history) }
    }
    var format: ColorFormat { ColorFormat(rawValue: d.string(forKey: Key.format) ?? "") ?? .hex }

    func applicationDidFinishLaunching(_ n: Notification) {
        d.register(defaults: [Key.menuBar: true, Key.shortcut: "⌃⌥C", Key.historySize: 10, Key.sound: true])
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            DispatchQueue.main.async { AppDelegate.shared.pick() }; return noErr
        }, 1, &spec, nil, nil)
        apply()
        NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppDelegate.shared.apply() }
        }
        if !d.bool(forKey: Key.menuBar) { showSettings() }
    }

    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showSettings(); return true
    }

    func apply() {
        let sc = d.string(forKey: Key.shortcut) ?? "⌃⌥C"
        let sig = sc == Shortcut.customID ? sc + Shortcut.named(sc).id : sc
        if sig != appliedShortcut {
            appliedShortcut = sig
            if let hk = hotKey { UnregisterEventHotKey(hk); hotKey = nil }
            let s = Shortcut.named(sc)
            if s.mods != 0 {
                RegisterEventHotKey(s.keyCode, s.mods, EventHotKeyID(signature: 0x43504B52, id: 1),
                                    GetApplicationEventTarget(), 0, &hotKey)
            }
        }
        let mb = d.bool(forKey: Key.menuBar)
        if mb != appliedMenuBar {
            appliedMenuBar = mb
            if mb {
                let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
                item.button?.image = NSImage(systemSymbolName: "eyedropper.halffull", accessibilityDescription: "Swatchy")
                let menu = NSMenu(); menu.delegate = self; item.menu = menu
                statusItem = item
                NSApp.setActivationPolicy(.accessory)
            } else {
                if let s = statusItem { NSStatusBar.system.removeStatusItem(s) }
                statusItem = nil
                NSApp.setActivationPolicy(.regular)
            }
        }
        let max = d.integer(forKey: Key.historySize)
        if history.count > max { history = Array(history.prefix(max)) }
    }

    func suspendHotKey() { if let hk = hotKey { UnregisterEventHotKey(hk); hotKey = nil }; appliedShortcut = "" }
    func resumeHotKey() { apply() }

    // Rebuild menu each time it opens so history is current.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let s = Shortcut.named(d.string(forKey: Key.shortcut) ?? "")
        let pickItem = menu.addItem(withTitle: "Pick Color" + (s.mods != 0 ? "   \(s.id)" : ""),
                                    action: #selector(pickAction), keyEquivalent: "")
        pickItem.target = self
        menu.addItem(.separator())
        if history.isEmpty {
            menu.addItem(withTitle: "No picks yet", action: nil, keyEquivalent: "").isEnabled = false
        }
        for h in history {
            let it = menu.addItem(withTitle: format.string(h), action: #selector(copyAction(_:)), keyEquivalent: "")
            it.target = self; it.representedObject = h; it.image = swatch(h)
        }
        if !history.isEmpty {
            menu.addItem(withTitle: "Clear History", action: #selector(clearAction), keyEquivalent: "").target = self
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Settings…", action: #selector(settingsAction), keyEquivalent: ",").target = self
        menu.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    func swatch(_ h: String) -> NSImage {
        NSImage(size: NSSize(width: 14, height: 14), flipped: false) { r in
            let p = NSBezierPath(roundedRect: r.insetBy(dx: 0.5, dy: 0.5), xRadius: 3, yRadius: 3)
            nsColor(h).setFill(); p.fill()
            NSColor.gray.withAlphaComponent(0.5).setStroke(); p.stroke(); return true
        }
    }

    @objc func pickAction() { pick() }
    @objc func copyAction(_ i: NSMenuItem) { if let h = i.representedObject as? String { copy(h) } }
    @objc func clearAction() { history = [] }
    @objc func settingsAction() { showSettings() }

    var crosshairPicker: CrosshairPicker?

    func pick() {
        if d.bool(forKey: Key.crosshair) {
            crosshairPicker?.finish(nil)
            crosshairPicker = CrosshairPicker { [weak self] c in
                self?.crosshairPicker = nil
                self?.record(c)
            }
            return
        }
        NSColorSampler().show { [weak self] c in self?.record(c) }
    }

    func record(_ color: NSColor?) {
        guard let c = color?.usingColorSpace(.sRGB) else { return }
        let hex = String(format: "%02X%02X%02X", Int((c.redComponent * 255).rounded()),
                         Int((c.greenComponent * 255).rounded()), Int((c.blueComponent * 255).rounded()))
        var h = history.filter { $0 != hex }
        h.insert(hex, at: 0)
        history = Array(h.prefix(max(1, d.integer(forKey: Key.historySize))))
        copy(hex)
    }

    func copy(_ hex: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(format.string(hex), forType: .string)
        if d.bool(forKey: Key.sound) { NSSound(named: "Pop")?.play() }
        if let b = statusItem?.button {   // brief swatch flash in menu bar as feedback
            let old = b.image; b.image = swatch(hex)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { b.image = old }
        }
    }

    func showSettings() {
        if window == nil {
            let w = NSWindow(contentViewController: NSHostingController(rootView: SettingsView()))
            w.title = "Swatchy"; w.styleMask = [.titled, .closable, .miniaturizable]
            w.isReleasedWhenClosed = false; w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

// MARK: - Crosshair picker

// Full-screen overlay per display with a "+" cursor. Screens are captured once at start;
// click samples that capture, Esc or right-click cancels.
final class CrosshairPicker {
    var windows: [NSWindow] = []
    var monitor: Any?
    let done: (NSColor?) -> Void

    static let cursor: NSCursor = {
        let size = 23.0, mid = size / 2
        let img = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
            func plus(_ w: CGFloat, _ c: NSColor) {
                let p = NSBezierPath(); p.lineWidth = w
                p.move(to: NSPoint(x: mid, y: 1)); p.line(to: NSPoint(x: mid, y: size - 1))
                p.move(to: NSPoint(x: 1, y: mid)); p.line(to: NSPoint(x: size - 1, y: mid))
                c.setStroke(); p.stroke()
            }
            plus(3, .white); plus(1, .black); return true
        }
        return NSCursor(image: img, hotSpot: NSPoint(x: mid, y: mid))
    }()

    init(done: @escaping (NSColor?) -> Void) {
        self.done = done
        for screen in NSScreen.screens {
            guard let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID,
                  let img = CGDisplayCreateImage(id) else { continue }
            let w = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
            w.level = .screenSaver; w.isOpaque = false; w.hasShadow = false
            w.backgroundColor = NSColor(white: 0, alpha: 0.001)  // non-zero alpha so clicks land here
            w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            w.contentView = OverlayView(rep: NSBitmapImageRep(cgImage: img), picker: self)
            w.setFrame(screen.frame, display: false)
            w.orderFrontRegardless()
            windows.append(w)
        }
        guard !windows.isEmpty else { done(nil); return }
        NSApp.activate(ignoringOtherApps: true)
        windows.first(where: { $0.frame.contains(NSEvent.mouseLocation) })?.makeKey()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            if e.keyCode == UInt16(kVK_Escape) { self?.finish(nil); return nil }
            return e
        }
        Self.cursor.set()
    }

    func finish(_ c: NSColor?) {
        if let m = monitor { NSEvent.removeMonitor(m) }; monitor = nil
        windows.forEach { $0.orderOut(nil) }; windows = []
        NSCursor.arrow.set()
        done(c)
    }

    final class OverlayView: NSView {
        let rep: NSBitmapImageRep
        weak var picker: CrosshairPicker?
        init(rep: NSBitmapImageRep, picker: CrosshairPicker) {
            self.rep = rep; self.picker = picker; super.init(frame: .zero)
        }
        required init?(coder: NSCoder) { nil }
        override var acceptsFirstResponder: Bool { true }
        override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
        override func resetCursorRects() { addCursorRect(bounds, cursor: CrosshairPicker.cursor) }
        override func mouseMoved(with e: NSEvent) { CrosshairPicker.cursor.set() }
        override func rightMouseDown(with e: NSEvent) { picker?.finish(nil) }
        override func mouseDown(with e: NSEvent) {
            let p = convert(e.locationInWindow, from: nil)
            let sx = CGFloat(rep.pixelsWide) / bounds.width, sy = CGFloat(rep.pixelsHigh) / bounds.height
            let x = min(max(Int(p.x * sx), 0), rep.pixelsWide - 1)
            let y = min(max(Int((bounds.height - p.y) * sy), 0), rep.pixelsHigh - 1)
            picker?.finish(rep.colorAt(x: x, y: y))
        }
    }
}

let app = NSApplication.shared
app.delegate = AppDelegate.shared
app.run()
