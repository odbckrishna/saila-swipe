import SwiftUI

/// One colour theme for the whole app. Picking a theme on the home screen
/// changes every screen, because every view reads `AppSettings.theme`.
struct AppTheme: Identifiable, Equatable {
    let id: String
    let card: Color     // dark panels (storage card, end screen)
    let bar: Color      // light highlight (progress bars, star circle)
    let accent: Color   // buttons, keep actions, badges
    let soft: Color     // tinted backgrounds

    static let all: [AppTheme] = [
        AppTheme(id: "Sunset", card: Color(hex: 0x16161A), bar: Color(hex: 0xFF8A5B), accent: Color(hex: 0x1D4ED8), soft: Color(hex: 0xE0E9FF)),
        AppTheme(id: "Ocean", card: Color(hex: 0x0B3B5C), bar: Color(hex: 0x38BDF8), accent: Color(hex: 0x0E7490), soft: Color(hex: 0xDDF3FA)),
        AppTheme(id: "Lavender", card: Color(hex: 0x3B2370), bar: Color(hex: 0xC4B5FD), accent: Color(hex: 0x7C3AED), soft: Color(hex: 0xEDE6FE)),
        AppTheme(id: "Forest", card: Color(hex: 0x1E4D2B), bar: Color(hex: 0x86EFAC), accent: Color(hex: 0x15803D), soft: Color(hex: 0xE1F5E7)),
        AppTheme(id: "Rose", card: Color(hex: 0x7A1F3D), bar: Color(hex: 0xFDA4AF), accent: Color(hex: 0xBE185D), soft: Color(hex: 0xFCE7EF))
    ]

    static func named(_ id: String) -> AppTheme { all.first { $0.id == id } ?? all[0] }
}

enum Brand {
    static let orange = Color(hex: 0xFF8A3D)
    static let orangeDeep = Color(hex: 0xEE6410)
    static let blue = Color(hex: 0x1D4ED8)
    static let blueLight = Color(hex: 0x9DBBFF)
    static let delete = Color(hex: 0xC2410C)
    static let deleteEdge = Color(hex: 0x7C2A07)
    static let gold = Color(hex: 0xF5B301)
    static let ink = Color(hex: 0x16161A)
    static let muted = Color(hex: 0x5C5C66)
    static let line = Color(hex: 0xECEAE4)
}

/// Settings saved on the phone between launches.
final class AppSettings: ObservableObject {
    @AppStorage("themeName") var themeName: String = "Sunset" { willSet { objectWillChange.send() } }
    @AppStorage("musicOn") var musicOn: Bool = false { willSet { objectWillChange.send() } }
    @AppStorage("questDay") private var questDay: String = ""
    @AppStorage("questCount") private var storedQuestCount: Int = 0
    @AppStorage("coins") var coins: Int = 0 { willSet { objectWillChange.send() } }

    let dailyGoal = 50

    var theme: AppTheme { AppTheme.named(themeName) }

    /// Photos cleared today; resets each new day.
    var questCount: Int {
        get { questDay == Self.today ? storedQuestCount : 0 }
        set {
            objectWillChange.send()
            if questDay != Self.today { questDay = Self.today }
            storedQuestCount = newValue
        }
    }

    private static var today: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

/// The chunky "game" button: a raised face with a thick bottom edge that
/// presses down when tapped.
struct ChunkyButtonStyle: ButtonStyle {
    var fill: Color
    var edge: Color
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(RoundedRectangle(cornerRadius: 16).fill(fill))
            .background(RoundedRectangle(cornerRadius: 16).fill(edge).offset(y: pressed ? 1 : 5))
            .offset(y: pressed ? 4 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: pressed)
    }
}
