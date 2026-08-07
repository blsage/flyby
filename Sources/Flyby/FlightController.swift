import AppKit
import SwiftUI

@MainActor
@Observable
final class FlightController {
    private var windows: [OverlayWindow] = []
    private var engineSound: EngineSound?
    private var teardownTask: Task<Void, Never>?

    private(set) var isFlying = false

    func start(_ configuration: FlybyConfiguration) {
        stop()
        PlaneScene.useToyBiplane = configuration.style == .biplane
        PlaneScene.useJet = configuration.style == .jet

        if configuration.sound {
            let sound = EngineSound(configuration: configuration)
            sound.start()
            engineSound = sound
        }

        let startDate = Date.now
        for screen in targetScreens(configuration) {
            let window = OverlayWindow(screen: screen)
            let hosting = NSHostingView(rootView: FlybyView(configuration: configuration, startDate: startDate))
            hosting.frame = CGRect(origin: .zero, size: screen.frame.size)
            hosting.autoresizingMask = [.width, .height]
            window.contentView = hosting
            window.orderFrontRegardless()
            windows.append(window)
        }
        isFlying = true

        guard !configuration.loops else { return }
        teardownTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(configuration.duration + 0.5))
            guard !Task.isCancelled else { return }
            self?.stop()
        }
    }

    func stop() {
        teardownTask?.cancel()
        teardownTask = nil
        engineSound?.stop()
        engineSound = nil
        for window in windows {
            window.orderOut(nil)
        }
        windows.removeAll()
        isFlying = false
    }

    private func targetScreens(_ configuration: FlybyConfiguration) -> [NSScreen] {
        guard !configuration.allScreens else { return NSScreen.screens }
        return [NSScreen.main].compactMap { $0 }
    }
}
