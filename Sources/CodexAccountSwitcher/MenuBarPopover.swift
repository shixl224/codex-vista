import SwitcherCore
import AppKit
import SwiftUI

struct MenuBarPopover: View {
    @ObservedObject var model: AppModel
    @AppStorage("vista.hideLimits") private var hideLimits = false
    @ViewState private var confirm = false
    @ViewState private var page: PopoverPage = .accounts
    @ViewState private var accountListMaxHeight = Self.accountListMaxHeight(on: NSScreen.main)

    var body: some View {
        VStack(spacing: 0) {
            if let error = model.visibleError {
                InlineErrorBanner(
                    title: model.text(error.titleKey),
                    message: error.messageKey.map(model.text) ?? error.message,
                    dismissTitle: model.text("ok"),
                    onDismiss: model.dismissError
                )
                Divider()
            }

            Group {
                switch page {
                case .accounts:
                    accountPage
                case .manageAccounts:
                    ManageAccountsView(model: model) {
                        page = .accounts
                    }
                    .disabled(model.companion)
                case .settings:
                    SettingsView(model: model) {
                        page = .accounts
                    }
                case let .confirmSwitch(account):
                    SwitchConfirmationPage(
                        model: model,
                        account: account,
                        onCancel: {
                            page = .accounts
                        },
                        onConfirm: {
                            page = .accounts
                            Task { await model.switchAccount(to: account.id) }
                        }
                    )
                    .disabled(model.companion)
                }
            }
        }
        .frame(width: 400)
        .environment(\.locale, Locale(identifier: "en_US"))
        .contextMenu {
            Button(hideLimits ? "Show Quotas" : "Hide Quotas") {
                hideLimits.toggle()
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .confirmationDialog("Enable Account Management", isPresented: $confirm) {
            Button("Quit Original and Enable Management") {
                Task { await model.enableManagement() }
            }
            Button(model.text("cancel"),role: .cancel) {}
        } message: {
            Text("Vista is showing a read-only preview. Finish any pending actions in Codex Account Switcher before quitting it. Vista will keep your current account and settings.")
        }
        .onAppear {
            page = model.isAddingAccount ? .manageAccounts : .accounts
            accountListMaxHeight = Self.accountListMaxHeight(
                on: NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main
            )
        }
        .task {
            await model.refreshVista()
        }
    }

    private var accountPage: some View {
        VStack(spacing: 0) {
            if model.companion && (model.cacheFailed || (model.lastSample?.timeIntervalSinceNow ?? 0) < -660) {
                Text("Preview data is out of date. Check Codex Account Switcher.")
                    .font(.caption).foregroundStyle(.orange).padding(8)
            }
            if !model.activeIdentityConfirmed || !model.antigravityActiveIdentityConfirmed {
                HStack(spacing: 8) {
                    Text(model.text("active_unconfirmed"))
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    Button(model.text("manage")) {
                        if model.companion { confirm = true } else { page = .manageAccounts }
                    }
                    .fixedSize()
                    .disabled(model.isMutating)
                }
                .font(.caption)
                .foregroundStyle(.orange)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(.orange.opacity(0.08))
            }

            if model.accounts.isEmpty {
                Text(model.text("no_accounts"))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
            } else {
                let orderedAccounts = model.codexAccounts + model.antigravityAccounts
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    CappedScrollList(
                        items: orderedAccounts,
                        limit: model.settings.popoverAccountRows.rawValue,
                        maxHeight: accountListMaxHeight
                    ) { items in
                        accountList(items, now: context.date)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }

            Divider()
            HStack(spacing: 2) {
                FooterAction(
                    title: model.text("manage"),
                    systemImage: "person.2"
                ) {
                    if model.companion { confirm = true } else { page = .manageAccounts }
                }
                .disabled(model.isMutating)

                FooterAction(
                    title: model.text("settings"),
                    systemImage: "gearshape"
                ) {
                    if model.companion { confirm = true } else { page = .settings }
                }
                .disabled(model.isMutating)

                FooterAction(
                    title: model.text("quit"),
                    systemImage: "power",
                    shortcut: KeyboardShortcut("q", modifiers: .command)
                ) {
                    NSApp.terminate(nil)
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 5)
        }
    }

    private static func accountListMaxHeight(on screen: NSScreen?) -> CGFloat? {
        // Leave space for the footer, update banner, and status messages.
        screen.map { $0.visibleFrame.height * 0.75 }
    }

    private func accountList(_ accounts: [AccountProfile], now: Date) -> some View {
        let codexItems = accounts.filter { $0.provider == .codex }
        let antigravityItems = accounts.filter { $0.provider == .antigravity }
        let showGroupHeaders = !model.antigravityAccounts.isEmpty
        return VStack(alignment: .leading, spacing: 8) {
            if !codexItems.isEmpty {
                if showGroupHeaders {
                    HStack {
                        groupHeader(model.text("provider_codex"))
                        Spacer()
                        if model.companion {
                            Button { confirm = true } label: {
                                Image(systemName:"eye").font(.system(size:11)).foregroundStyle(.secondary)
                            }.buttonStyle(.plain).padding(.trailing,10)
                             .help("Read-only preview · Enable account management")
                        }
                    }
                }
                ForEach(codexItems) { account in
                    accountButton(account, now: now)
                }
            }
            if !antigravityItems.isEmpty {
                if !codexItems.isEmpty {
                    Divider()
                        .padding(.vertical, 2)
                }
                if showGroupHeaders {
                    groupHeader(model.text("provider_antigravity"))
                }
                ForEach(antigravityItems) { account in
                    accountButton(account, now: now)
                }
            }
        }
        .padding(8)
    }

    private func groupHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 10.5, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 8)
            .padding(.top, 2)
    }

    private func accountButton(_ account: AccountProfile, now: Date) -> some View {
        let isActive = model.isActive(account)
        return Button {
            if model.companion { confirm = true } else if isActive {
                NSApp.keyWindow?.close()
            } else {
                page = .confirmSwitch(account)
            }
        } label: {
            AccountRow(
                account: account,
                usageState: model.usageStates[account.id] ?? .idle,
                subscription: model.subscriptionSnapshots[account.id],
                subscriptionState: model.subscriptionStates[account.id] ?? .idle,
                isActive: isActive,
                language: model.settings.language,
                showsFiveHourUsage: model.settings.showsFiveHourUsage,
                hideLimits: hideLimits,
                workspaceReverted: model.revertedWorkspaceAccountIDs.contains(account.id),
                now: now
            )
            .equatable()
        }
        .buttonStyle(.plain)
        .disabled(model.isMutating)
    }
}

private enum PopoverPage {
    case accounts
    case manageAccounts
    case settings
    case confirmSwitch(AccountProfile)
}

private struct SwitchConfirmationPage: View {
    @ObservedObject var model: AppModel
    let account: AccountProfile
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            PopoverHeader(
                title: model.format("switch_title", account.confirmationTitle),
                backTitle: model.text("cancel"),
                onBack: onCancel
            )

            Divider()

            VStack(alignment: .leading, spacing: 14) {
                if let email = account.labeledEmail {
                    Text(verbatim: email)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
                Text(model.text(account.provider == .antigravity ? "switch_antigravity_body" : "switch_body"))
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 7) {
                    Button(model.text("cancel"), action: onCancel)
                        .buttonStyle(.bordered)
                        .frame(maxWidth: .infinity)

                    Button(model.text("switch"), action: onConfirm)
                        .buttonStyle(.borderedProminent)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(14)
        }
    }
}

private struct InlineErrorBanner: View {
    let title: String
    let message: String
    let dismissTitle: String
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 11))
                .foregroundStyle(.orange)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11.5, weight: .semibold))
                Text(message)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 4)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .semibold))
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(dismissTitle)
            .help(dismissTitle)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.08))
    }
}

private struct FooterAction: View {
    let title: String
    let systemImage: String
    var shortcut: KeyboardShortcut?
    let action: () -> Void

    @ViewState private var isHovering = false

    init(
        title: String,
        systemImage: String,
        shortcut: KeyboardShortcut? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.shortcut = shortcut
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 11.5, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.80)
                .padding(.horizontal, 5)
                .frame(maxWidth: .infinity, minHeight: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .keyboardShortcut(shortcut)
        .frame(maxWidth: .infinity)
        .background(
            Color.primary.opacity(isHovering ? 0.06 : 0),
            in: RoundedRectangle(cornerRadius: 7, style: .continuous)
        )
        .onHover { isHovering = $0 }
    }
}
