import SwitcherCore
import AppKit
import SwiftUI

/// Resolves directly to `SwiftUI.State` property wrapper rather than the SDK macro overload,
/// allowing builds under both Command Line Tools and full Xcode.
typealias ViewState<Value> = SwiftUI.State<Value>

@main
struct SwitcherApp: App {
    @NSApplicationDelegateAdaptor(SwitcherAppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarPopover(model: appDelegate.model)
        } label: {
            MenuBarStatusLabel(model: appDelegate.model)
        }
        .menuBarExtraStyle(.window)
        .commands {
            QuitApplicationCommands(model: appDelegate.model)
        }
    }
}

private struct MenuBarStatusLabel: View {
    @AppStorage("vista.hideLimits") private var hideLimits = false
    @ObservedObject var model: AppModel


    var body: some View {
        HStack(spacing: 4) {
            Image(nsImage: DoubleRing.menuImage)
                .renderingMode(.template)
                .frame(width: 18, height: 18)
                .accessibilityHidden(true)
            if !hideLimits, model.settings.showsMenuBarPercentage,
               let remainingPercent = model.activeRemainingPercent {
                Text("\(remainingPercent)%")
                    .monospacedDigit()
            }
        }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(menuBarAccessibilityLabel)
    }

    private var menuBarAccessibilityLabel: String {
        let updateStatus = ""
        guard !hideLimits, model.settings.showsMenuBarPercentage,
              let remainingPercent = model.activeRemainingPercent
        else {
            return "Codex Vista" + updateStatus
        }
        let windowSuffix = model.activeUsageWindow.map { window in
            " (" + model.text(window == .fiveHour ? "five_hour" : "weekly") + ")"
        } ?? ""
        return "Codex Vista, \(remainingPercent)%\(windowSuffix)" + updateStatus
    }
}

private struct QuitApplicationCommands: Commands {
    @ObservedObject var model: AppModel

    var body: some Commands {
        CommandGroup(replacing: .appTermination) {
            Button(model.text("quit")) {
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
    }
}
