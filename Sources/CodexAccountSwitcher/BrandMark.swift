import AppKit
import SwiftUI
import SwitcherCore

enum Ink {
    static let blue = Color(red: 0.12, green: 0.49, blue: 0.97)
    static let violet = Color(red: 0.48, green: 0.37, blue: 0.94)
    static let coral = Color(red: 0.93, green: 0.47, blue: 0.28)
    static let mint = Color(red: 0.07, green: 0.70, blue: 0.51)
    static func tint(_ brand: String) -> Color {
        switch brand.lowercased() {
        case "gemini", "antigravity": violet
        case "claude": coral
        default: blue
        }
    }
}
struct BrandMark: View {
    let name: String
    let size: CGFloat
    private static let icons: [String:NSImage] = {
        let base = URL(fileURLWithPath: "/Applications/CodexBar.app/Contents/Resources/")
        var result = [String:NSImage]()
        for brand in ["codex","antigravity","claude","gemini"] {
            let file = brand == "gemini" ? "ProviderIcon-gemini.svg" : "Brand-ProviderIcon-\(brand)." + (brand == "claude" ? "svg" : "png")
            if let image = NSImage(contentsOf: base.appendingPathComponent(file)) { result[brand] = image }
        }
        return result
    }()
    var body: some View {
        let key = name.lowercased()
        Group {
            if let image = Self.icons[key] {
                if key == "gemini" {
                    Image(nsImage: image).renderingMode(.template).resizable().scaledToFit()
                        .foregroundStyle(LinearGradient(colors:[.pink,Ink.violet,Ink.blue],startPoint:.topLeading,endPoint:.bottomTrailing))
                } else {
                    Image(nsImage: image).renderingMode(.original).resizable().scaledToFit()
                }
            } else {
                Image(systemName: key == "codex" ? "terminal.fill" : (key == "claude" ? "sun.max.fill" : "sparkles"))
                    .resizable().scaledToFit().foregroundStyle(Ink.tint(key))
            }
        }.frame(width:size,height:size).accessibilityHidden(true)
    }
}

extension AppLanguage {
    var vistaChinese: Bool {
        self == .simplifiedChinese || (self == .system && L10n.resolvedSystemLanguage == .simplifiedChinese)
    }
}
