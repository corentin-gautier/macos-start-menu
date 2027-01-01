import AppKit
import OpenDirectory

enum SystemAction: String, CaseIterable, Identifiable {
    case appStore, activityMonitor, forceQuit, settings, aboutThisMac
    case lock, logOut, sleep, restart, shutDown

    var id: String { rawValue }

    static let tools: [SystemAction] = [.appStore, .activityMonitor, .forceQuit, .settings, .aboutThisMac]
    static let session: [SystemAction] = [.lock, .logOut]
    static let power: [SystemAction] = [.sleep, .restart, .shutDown]

    /// The macOS shortcut doing the same thing, shown in the tooltip.
    var shortcut: String? {
        switch self {
        case .lock: "⌃⌘Q"
        case .logOut: "⇧⌘Q"
        case .forceQuit: "⌥⌘⎋"
        default: nil
        }
    }

    /// Option-click skips the confirmation, and so does ⌥ in the shortcut.
    func shortcut(immediate: Bool) -> String? {
        immediate && self == .logOut ? "⌥⇧⌘Q" : shortcut
    }

    /// Symbol point size: narrow glyphs are bumped up to look as big as the
    /// others (the lock looked smaller than the log out arrow).
    var symbolSize: CGFloat {
        switch self {
        case .lock: 16
        default: 14
        }
    }

    /// Shown with the app's real icon instead of a symbol.
    var appIconURL: URL? {
        switch self {
        case .appStore: NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.AppStore")
        default: nil
        }
    }

    var supportsImmediate: Bool {
        switch self {
        case .logOut, .restart, .shutDown: true
        default: false
        }
    }

    func title(immediate: Bool) -> String {
        guard immediate, supportsImmediate else { return title }
        if title.hasSuffix("…") { return String(title.dropLast()) }
        if title.hasSuffix("...") { return String(title.dropLast(3)) }
        return title
    }

    var title: String {
        switch self {
        case .appStore: L("App Store")
        case .activityMonitor: L("Activity Monitor")
        case .forceQuit: L("Force Quit…")
        case .settings: L("System Settings")
        case .aboutThisMac: L("About This Mac")
        case .lock: L("Lock Screen")
        case .logOut: L("Log Out…")
        case .sleep: L("Sleep")
        case .restart: L("Restart…")
        case .shutDown: L("Shut Down…")
        }
    }

    var symbol: String {
        switch self {
        case .appStore: "bag"
        case .activityMonitor: "waveform.path.ecg"
        case .forceQuit: "xmark.octagon"
        case .settings: "gearshape"
        case .aboutThisMac: "info.circle"
        case .lock: "lock"
        case .logOut: "rectangle.portrait.and.arrow.right"
        case .sleep: "moon"
        case .restart: "arrow.clockwise"
        case .shutDown: "power"
        }
    }

    /// Runs the action. The panel is already hidden at this point.
    func perform(immediate: Bool = false) {
        switch self {
        case .appStore: Self.openApp(bundleID: "com.apple.AppStore")
        case .activityMonitor: Self.openApp(bundleID: "com.apple.ActivityMonitor")
        case .settings: Self.openApp(bundleID: "com.apple.systempreferences")
        case .aboutThisMac:
            Self.openApp(url: URL(fileURLWithPath: "/System/Library/CoreServices/Applications/About This Mac.app"))
        case .forceQuit:
            break // Shown inside the panel (see StartMenuModel.showForceQuit).
        case .lock: Self.lockScreen()
        case .sleep: Self.run("/usr/bin/pmset", ["sleepnow"])
        // The loginwindow events below show the system confirmation dialog
        // unless `immediate` is true (Option-click), which acts right away.
        case .logOut: Self.sendLoginwindowEvent(immediate ? "rlgo" : "logo")
        case .restart: Self.sendLoginwindowEvent(immediate ? "rest" : "rrst")
        case .shutDown: Self.sendLoginwindowEvent(immediate ? "shut" : "rsdn")
        }
    }

    static func openApp(bundleID: String) {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return }
        openApp(url: url)
    }

    static func openApp(url: URL) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: configuration)
    }

    private static func sendLoginwindowEvent(_ code: String) {
        run("/usr/bin/osascript", ["-e", "tell application \"loginwindow\" to «event aevt\(code)»"])
    }

    private static func lockScreen() {
        typealias LockFunction = @convention(c) () -> Int32
        if let handle = dlopen("/System/Library/PrivateFrameworks/login.framework/Versions/Current/login", RTLD_NOW),
           let symbol = dlsym(handle, "SACLockScreenImmediate") {
            _ = unsafeBitCast(symbol, to: LockFunction.self)()
        } else {
            postKey(12, flags: [.maskCommand, .maskControl]) // ⌃⌘Q
        }
    }

    private static func postKey(_ keyCode: CGKeyCode, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        for isDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: isDown)
            event?.flags = flags
            event?.post(tap: .cghidEventTap)
        }
    }

    private static func run(_ path: String, _ arguments: [String]) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        try? process.run()
    }
}

enum UserProfile {
    /// `STARTMENU_DEMO=1` shows a generic account, for screenshots.
    static let isDemo = ProcessInfo.processInfo.environment["STARTMENU_DEMO"] == "1"

    static var fullName: String { isDemo ? "John Appleseed" : NSFullUserName() }

    /// The account picture from the local directory (as shown in Users & Groups).
    static func loadAvatar() -> NSImage? {
        if isDemo { return nil }
        guard let node = try? ODNode(session: ODSession.default(), type: ODNodeType(kODNodeTypeLocalNodes)),
              let record = try? node.record(
                withRecordType: kODRecordTypeUsers,
                name: NSUserName(),
                attributes: [kODAttributeTypeJPEGPhoto, kODAttributeTypePicture]
              )
        else { return nil }

        if let data = (try? record.values(forAttribute: kODAttributeTypeJPEGPhoto))?.first as? Data,
           let image = NSImage(data: data) {
            return image
        }
        if let path = (try? record.values(forAttribute: kODAttributeTypePicture))?.first as? String {
            return NSImage(contentsOfFile: path)
        }
        return nil
    }
}
