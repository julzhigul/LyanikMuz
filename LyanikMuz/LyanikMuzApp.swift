import SwiftUI

@main
struct LyanikMuzApp: App {
    @StateObject private var library = LibraryStore()
    @StateObject private var player = AudioPlayerManager()
    @StateObject private var authManager = AuthenticationManager()

    init() {
        // Настройка внешнего вида навигации и таббара под нашу дизайн-систему
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(Color.lmBackground)
        navAppearance.titleTextAttributes = [
            .foregroundColor: UIColor(Color.lmLemon),
            .font: UIFont(name: "AvenirNext-Bold", size: 18) ?? UIFont.boldSystemFont(ofSize: 18)
        ]
        navAppearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Color.lmLilac),
            .font: UIFont(name: "AvenirNext-Heavy", size: 32) ?? UIFont.boldSystemFont(ofSize: 32)
        ]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    RootView()
                        .environmentObject(library)
                        .environmentObject(player)
                        .environmentObject(authManager)
                        .onAppear {
                            // Устанавливаем замыкание для получения URL файлов
                            player.getFileURL = { track in
                                library.fileURL(for: track)
                            }
                            
                            // Устанавливаем замыкание для записи статистики
                            player.onTrackFinished = { track, duration in
                                library.recordTrackPlay(track, duration: duration)
                            }
                        }
                } else {
                    AuthenticationView()
                        .environmentObject(authManager)
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
