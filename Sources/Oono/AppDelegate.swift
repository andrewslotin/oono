import AppKit
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private enum Status {
        case active, paused, needsPermission, naturalScrollingOff
    }

    private static let reverseKey = "reverseMouseWheel"

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let scrollTap = ScrollTap { AppDelegate.isReverseEnabled && AppDelegate.isNaturalScrollingOn }

    private static var isReverseEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: reverseKey) }
        set { UserDefaults.standard.set(newValue, forKey: reverseKey) }
    }

    /// The system-wide setting. macOS leaves it unset until it's first changed; the default is on.
    private static var isNaturalScrollingOn: Bool {
        UserDefaults.standard.object(forKey: "com.apple.swipescrolldirection") as? Bool ?? true
    }

    private var status: Status {
        if !scrollTap.isRunning { return .needsPermission }
        if !Self.isReverseEnabled { return .paused }
        if !Self.isNaturalScrollingOn { return .naturalScrollingOff }
        return .active
    }

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.register(defaults: [Self.reverseKey: true])

        statusItem.button?.image = NSImage(
            systemSymbolName: "computermouse", accessibilityDescription: "Oono")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        // The value of kAXTrustedCheckOptionPrompt, which Swift 6 rejects as a mutable global.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        refresh()

        // macOS doesn't announce permission changes, so poll for them.
        let timer = Timer(
            timeInterval: 2, target: self, selector: #selector(refresh), userInfo: nil, repeats: true)
        timer.tolerance = 1
        RunLoop.main.add(timer, forMode: .common)
    }

    @objc private func refresh() {
        if AXIsProcessTrusted() {
            scrollTap.start()
        } else {
            scrollTap.stop()
        }
        statusItem.button?.appearsDisabled = status != .active
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        refresh()
        menu.removeAllItems()

        switch status {
        case .active:
            menu.addItem(withTitle: "Active", action: nil, keyEquivalent: "")
        case .paused:
            menu.addItem(withTitle: "Paused", action: nil, keyEquivalent: "")
        case .needsPermission:
            addItem("Needs Accessibility permission…", #selector(openAccessibilitySettings), to: menu)
        case .naturalScrollingOff:
            addItem("Natural scrolling is off…", #selector(openMouseSettings), to: menu)
        }

        menu.addItem(.separator())
        addItem("Reverse mouse wheel", #selector(toggleReverse), to: menu)
            .state = Self.isReverseEnabled ? .on : .off
        addItem("Launch at login", #selector(toggleLaunchAtLogin), to: menu)
            .state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(.separator())
        menu.addItem(
            withTitle: "Quit Oono", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    @discardableResult
    private func addItem(_ title: String, _ action: Selector, to menu: NSMenu) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    // MARK: - Actions

    @objc private func toggleReverse() {
        Self.isReverseEnabled.toggle()
        refresh()
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .requiresApproval: SMAppService.openSystemSettingsLoginItems()
            default: try service.register()
            }
        } catch {
            NSApp.activate()
            NSAlert(error: error).runModal()
        }
    }

    @objc private func openAccessibilitySettings() {
        openSettings("com.apple.preference.security?Privacy_Accessibility")
    }

    @objc private func openMouseSettings() {
        openSettings("com.apple.Mouse-Settings.extension")
    }

    private func openSettings(_ pane: String) {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:\(pane)")!)
    }
}
