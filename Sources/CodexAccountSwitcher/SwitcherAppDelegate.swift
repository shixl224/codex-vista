import AppKit
import Combine
import SwiftUI
import UserNotifications

@MainActor
final class SwitcherAppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    let model = AppModel.live()
    private var watch: Task<Void, Never>?
    private var wakeObservation: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if Bundle.main.bundleIdentifier != nil {
            UNUserNotificationCenter.current().delegate = self
            model.onLowUsage = { [weak model] title, message in
                model?.postLowUsageNotification(title: title, message: message)
            }
        }

        wakeObservation = NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didWakeNotification)
            .sink { [weak self] _ in
                Task { @MainActor in await self?.model.refreshVista() }
            }
        if !model.companion { Task { await model.startBackgroundUsageRefresh() } }
        watch = Task { [weak self] in
            var tick = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled else { return }
                tick += 1
                if self.model.companion {
                    if tick % 20 == 0 { await self.model.refreshVista() }
                } else if AppModel.original != nil {
                    // Do not leave two background pollers writing to a shared store.
                    if !self.model.isMutating && !self.model.isAddingAccount { NSApp.terminate(nil) }
                }
            }
        }

    }

    func applicationWillTerminate(_ notification: Notification) {
        watch?.cancel()
        guard !model.companion else { return }
        model.cancelAddingAccount()
        model.stopBackgroundUsageRefresh()
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list]
    }
}
