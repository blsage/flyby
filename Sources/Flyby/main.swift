import AppKit
import SwiftUI

@MainActor
final class FlybyAppDelegate: NSObject, NSApplicationDelegate {
    private let launchConfiguration: FlybyConfiguration?
    private let controller = FlightController()
    private lazy var watcher = CalendarWatcher(controller: controller)
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?

    init(launchConfiguration: FlybyConfiguration?) {
        self.launchConfiguration = launchConfiguration
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        installStatusItem()

        if UserDefaults.standard.bool(forKey: "announceMeetings") {
            watcher.startWatching()
        }

        if let launchConfiguration {
            controller.start(launchConfiguration)
            if !launchConfiguration.loops {
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(launchConfiguration.duration + 0.5))
                    NSApp.terminate(nil)
                }
            }
        } else {
            Task { @MainActor in
                showPopover()
            }
        }
    }

    private func installStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(systemSymbolName: "airplane", accessibilityDescription: "Flyby")
        item.button?.action = #selector(togglePopover)
        item.button?.target = self
        statusItem = item
    }

    @objc private func togglePopover() {
        if let popover, popover.isShown {
            popover.performClose(nil)
        } else {
            showPopover()
        }
    }

    private func showPopover() {
        guard let button = statusItem?.button else { return }
        let popover = NSPopover()
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: ComposerView(controller: controller, watcher: watcher) { [weak popover] in
                popover?.performClose(nil)
            }
        )
        self.popover = popover
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }
}

let arguments = Array(CommandLine.arguments.dropFirst())
let launchConfiguration = arguments.isEmpty ? nil : FlybyConfiguration.parse(arguments)
let application = NSApplication.shared
let delegate = FlybyAppDelegate(launchConfiguration: launchConfiguration)
application.delegate = delegate
application.run()
