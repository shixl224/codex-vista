import Foundation
import Testing
import SwiftUI
import AppKit
import SwitcherCore
@testable import CodexAccountSwitcher

@MainActor struct VistaTests {
    @Test func doubleRingUsesATransparentMenuTemplate() throws {
        let icon = DoubleRing.menuImage
        #expect(icon.isTemplate)
        #expect(icon.size == NSSize(width: 18, height: 18))
        let data = try #require(icon.tiffRepresentation)
        let image = try #require(NSBitmapImageRep(data: data))
        let x = image.pixelsWide
        let y = image.pixelsHigh
        func alpha(_ u: Int, _ v: Int) -> CGFloat {
            image.colorAt(x: u * x / 18, y: v * y / 18)?.alphaComponent ?? 0
        }
        #expect(alpha(1, 1) < 0.1)
        #expect(alpha(6, 11) < 0.1)
        #expect(alpha(11, 6) < 0.1)
        #expect(alpha(11, 1) > 0.5)
        #expect(alpha(6, 16) > 0.5)
    }

    @Test func previewDoesNotWriteToStore() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
        let store = AccountStore(baseURL:root,activeHomeURL:root.appendingPathComponent("home"))
        let profiles = ["work@example.com","studio@example.com","design@example.com"].enumerated().map { index,name in
            AccountProfile(id:UUID(),provider:index == 2 ? .antigravity : .codex,displayName:name,email:name,accountID:nil,createdAt:Date())
        }
        let registry = AccountRegistry(activeAccountID:profiles[1].id,activeAntigravityAccountID:profiles[2].id,accounts:profiles)
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        try enc.encode(registry).write(to:root.appendingPathComponent("accounts.json"))
        let entries = profiles.enumerated().map { index, profile in
            UsageCacheEntry(profileID:profile.id,usage:WeeklyUsage(remainingPercent:[97,100,59][index],resetsAt:Date(),fiveHourRemainingPercent:index == 2 ? 99 : nil,fiveHourResetsAt:index == 2 ? Date() : nil, secondaryGroups: index == 2 ? [UsageGroup(name:"Claude",remainingPercent:100,fiveHourRemainingPercent:100)] : nil),fetchedAt:Date())
        }
        try enc.encode(UsageCache(entries:entries)).write(to:root.appendingPathComponent("usage-cache.json"))
        var settings = AppSettings.default
        // Simulate an upstream profile saved with a non-English preference.
        settings.language = .simplifiedChinese
        settings.showsFiveHourUsage = true
        try enc.encode(settings).write(to:root.appendingPathComponent("settings.json"))
        let model = AppModel(store:store,codex:CodexClient(),switchService:SwitchService(desktop:DesktopController(),store:store,codex:CredentialIdentity()))
        model.companion = true
        _ = try model.loadDisplayCache()
        #expect(model.accounts.count == 3)
        #expect(model.text("settings") == "Settings")
        #expect(model.text("resets") == "Resets")
        #expect(model.text("quit") == "Quit")
        if let folder = ProcessInfo.processInfo.environment["VISTA_LAYOUT_CHECK"] {
            for dark in [false,true] {
                let view = MenuBarPopover(model:model).environment(\.locale, Locale(identifier: "zh_CN")).environment(\.colorScheme,dark ? .dark : .light)
                let host = NSHostingView(rootView:view)
                host.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
                host.frame = NSRect(origin:.zero,size:host.fittingSize)
                host.layoutSubtreeIfNeeded()
                let rep = try #require(host.bitmapImageRepForCachingDisplay(in:host.bounds))
                host.cacheDisplay(in:host.bounds,to:rep)
                try rep.representation(using:.png,properties:[:])?.write(to: URL(fileURLWithPath:folder).appendingPathComponent(dark ? "dark.png" : "light.png"))
            }
        }
        #expect(model.isActive(profiles[1]))
        #expect(model.isActive(profiles[2]))
        #expect(model.usageStates[profiles[2].id]?.displayedUsage?.remainingPercent == 59)
        #expect(try FileManager.default.contentsOfDirectory(atPath:root.path).count == 3)
    }
}
