import SwiftUI

@main
struct SailaSwipeApp: App {
    @StateObject private var library = PhotoLibrary()
    @StateObject private var settings = AppSettings()
    @StateObject private var music = MusicPlayer()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(library)
                .environmentObject(settings)
                .environmentObject(music)
                .tint(settings.theme.accent)
                .task { await library.requestAccessAndLoad() }
        }
    }
}
