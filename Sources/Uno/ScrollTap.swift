import ApplicationServices

/// Intercepts scroll events system-wide and reverses the ones from a mouse wheel.
@MainActor
final class ScrollTap {
    private let shouldReverse: @MainActor () -> Bool
    private var port: CFMachPort?
    private var source: CFRunLoopSource?

    var isRunning: Bool { port != nil }

    /// - Parameter shouldReverse: Checked for every mouse wheel event.
    init(shouldReverse: @escaping @MainActor () -> Bool) {
        self.shouldReverse = shouldReverse
    }

    /// Does nothing if the tap is already running. Fails silently without the
    /// Accessibility permission; check `isRunning` afterwards.
    func start() {
        guard port == nil else { return }

        // The tap runs on the main run loop, so the callback is always on the main thread.
        let callback: CGEventTapCallBack = { _, type, event, context in
            let tap = Unmanaged<ScrollTap>.fromOpaque(context!).takeUnretainedValue()

            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                MainActor.assumeIsolated { tap.recover() }
            } else if event.isMouseWheel, MainActor.assumeIsolated({ tap.shouldReverse() }) {
                event.reverseScroll()
            }
            return Unmanaged.passUnretained(event)
        }

        guard
            let port = CGEvent.tapCreate(
                tap: .cgSessionEventTap,
                place: .headInsertEventTap,
                options: .defaultTap,
                eventsOfInterest: CGEventMask(1) << CGEventType.scrollWheel.rawValue,
                callback: callback,
                userInfo: Unmanaged.passUnretained(self).toOpaque()
            )
        else { return }

        let source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        self.port = port
        self.source = source
    }

    func stop() {
        guard let port else { return }
        CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        CFMachPortInvalidate(port)
        self.port = nil
        source = nil
    }

    /// macOS disables taps that respond slowly, and also when the permission is revoked.
    private func recover() {
        if let port, AXIsProcessTrusted() {
            CGEvent.tapEnable(tap: port, enable: true)
        } else {
            stop()
        }
    }
}
