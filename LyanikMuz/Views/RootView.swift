import SwiftUI

struct RootView: View {
    @EnvironmentObject var library: LibraryStore
    @EnvironmentObject var player: AudioPlayerManager
    @State private var showFullPlayer = false

    var body: some View {
        ZStack(alignment: .bottom) {
            NavigationStack {
                HomeView()
            }
            .tint(.lmLilac)

            if let track = player.currentTrack {
                MiniPlayerBar(track: track)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                    .onTapGesture { showFullPlayer = true }
            }
        }
        .background(Color.lmBackground.ignoresSafeArea())
        .sheet(isPresented: $showFullPlayer) {
            PlayerView()
        }
    }
}

struct MiniPlayerBar: View {
    let track: Track
    @EnvironmentObject var library: LibraryStore
    @EnvironmentObject var player: AudioPlayerManager

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(image: library.artworkImage(for: track), size: 40, cornerRadius: 8)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(track.artist) – \(track.title)")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.lmTextPrimary)
                    .lineLimit(1)
            }

            Spacer()
            
            // Кнопка "Предыдущий трек"
            Button {
                player.playPrevious()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.body)
                    .foregroundColor(.lmTextPrimary)
                    .frame(width: 32, height: 32)
            }

            // Кнопка "Играть/Пауза"
            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title3)
                    .foregroundColor(.lmBackground)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.lmLemon))
            }
            
            // Кнопка "Следующий трек"
            Button {
                player.playNext()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.body)
                    .foregroundColor(.lmTextPrimary)
                    .frame(width: 32, height: 32)
            }
        }
        .padding(10)
        .background(Color.lmSurfaceAlt)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
    }
}
