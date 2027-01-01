import SwitcherCore
import Combine
import Foundation
import ServiceManagement
import AppKit
import UserNotifications

enum LaunchAtLoginState: Equatable {
    case disabled
    case enabled
    case requiresApproval
    case unavailable

    init(status: SMAppService.Status) {
        switch status {
        case .notRegistered:
            self = .disabled
        case .enabled:
            self = .enabled
        case .requiresApproval:
            self = .requiresApproval
        case .notFound:
            self = .unavailable
        @unknown default:
            self = .unavailable
        }
    }

    var isOn: Bool {
        self == .enabled || self == .requiresApproval
    }
}

@MainActor
final class AppModel: AccountController, @MainActor ObservableObject {
    @Published private(set) var launchAtLoginState: LaunchAtLoginState = .disabled
    var onSettledChange: (@MainActor () -> Void)?

    override init(store: AccountStore, codex: any AccountClient, switchService: any SwitchServicing,
                  subscriptionClient: (any SubscriptionClient)? = nil,
                  antigravity: any AntigravityAccountClient = AntigravityClient()) {
        super.init(store: store, codex: codex, switchService: switchService,
                   subscriptionClient: subscriptionClient, antigravity: antigravity)
        onWillChange = { [weak self] in self?.objectWillChange.send() }
        onChange = { [weak self] in self?.onSettledChange?() }
        refreshLaunchAtLoginStatus()
    }

    @Published var companion = false
    @Published var switchingMode = false
    @Published var lastSample: Date?
    @Published var cacheFailed = false
    static var original: NSRunningApplication? {
        NSRunningApplication.runningApplications(withBundleIdentifier: "com.liuzhao.codex-account-switcher")
            .first { !$0.isTerminated }
    }

    func refreshVista() async {
        if companion {
            do { lastSample = try loadDisplayCache(); cacheFailed = false }
            catch { cacheFailed = true }
        } else {
            await start()
            refreshWeeklyUsage()
        }
    }

    func enableManagement() async {
        guard companion, !switchingMode else { return }
        switchingMode = true
        defer { switchingMode = false }
        if let original = Self.original {
            _ = original.terminate()
            for _ in 0..<60 where !original.isTerminated {
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
        guard Self.original == nil else { return }
        cacheFailed = false
        companion = false
        await startBackgroundUsageRefresh()
    }

    static func live() -> AppModel {
        let store = AccountStore()
        let codex = CodexClient()
        let model = AppModel(
            store: store,
            codex: codex,
            switchService: SwitchService(desktop: DesktopController(), store: store, codex: CredentialIdentity()),
            subscriptionClient: LiveSubscriptionClient(),
            antigravity: AntigravityClient()
        )
        model.companion = original != nil || CommandLine.arguments.contains("--preview")
        if model.companion {
            do { model.lastSample = try model.loadDisplayCache() }
            catch { model.cacheFailed = true }
        }
        return model
    }

    func chooseLowUsageThreshold(_ threshold: Int?) async {
        do {
            if threshold != nil, settings.lowUsageThreshold == nil {
                guard Bundle.main.bundleIdentifier != nil else {
                    showNotificationError(key: "low_usage_app_bundle")
                    return
                }
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert])
                guard granted else {
                    showNotificationError(key: "low_usage_permission")
                    return
                }
            }
            try await setLowUsageThreshold(threshold)
        } catch {
            reportError(error)
        }
    }

    func postLowUsageNotification(title: String, message: String) {
        Task {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = message
            do {
                try await UNUserNotificationCenter.current().add(
                    UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
                )
            } catch {
                reportError(error)
            }
        }
    }

    private func showNotificationError(key: String) {
        visibleError = OperationError(
            stage: nil,
            titleKey: "operation_failed",
            messageKey: key,
            message: text(key),
            underlyingDescription: nil
        )
    }

    var launchesAtLogin: Bool { launchAtLoginState.isOn }
    var launchAtLoginRequiresApproval: Bool { launchAtLoginState == .requiresApproval }
    var launchAtLoginUnavailable: Bool { launchAtLoginState == .unavailable }

    func refreshLaunchAtLoginStatus() {
        let next = LaunchAtLoginState(status: SMAppService.mainApp.status)
        if next != launchAtLoginState {
            launchAtLoginState = next
        }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
        } catch {
            reportError(error)
        }
        refreshLaunchAtLoginStatus()
    }

    func openLoginItemsSettings() { SMAppService.openSystemSettingsLoginItems() }

    func revealResetExpiryLog() {
        if FileManager.default.fileExists(atPath: resetExpiryLogURL.path) {
            NSWorkspace.shared.activateFileViewerSelecting([resetExpiryLogURL])
        } else {
            NSWorkspace.shared.activateFileViewerSelecting([resetExpiryLogURL.deletingLastPathComponent()])
        }
    }
}
