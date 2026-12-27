import SwiftUI

struct PlayerView: View {
    @EnvironmentObject var library: LibraryStore
    @EnvironmentObject var player: AudioPlayerManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 28) {
            Capsule()
                .fill(Color.lmTextSecondary.opacity(0.4))
                .frame(width: 40, height: 5)
                .padding(.top, 10)

            if let track = player.currentTrack {
                ArtworkView(image: library.artworkImage(for: track), size: 260, cornerRadius: 24)
                    .shadow(color: .lmLilac.opacity(0.3), radius: 20, y: 10)

                VStack(spacing: 6) {
                    Text(track.title)
                        .font(.title2.weight(.semibold))
                        .foregroundColor(.lmTextPrimary)
                        .multilineTextAlignment(.center)
                    Text(track.artist)
                        .font(.subheadline)
                        .foregroundColor(.lmTextSecondary)
                }
                .padding(.horizontal, 24)

                VStack(spacing: 6) {
                    Slider(
                        value: Binding(
                            get: { player.currentTime },
                            set: { player.seek(to: $0) }
                        ),
                        in: 0...(max(player.duration, 1))
                    )
                    .tint(.lmLilac)

                    HStack {
                        Text(formatted(player.currentTime))
                        Spacer()
                        Text(formatted(player.duration))
                    }
                    .font(.caption)
                    .foregroundColor(.lmTextSecondary)
                }
                .padding(.horizontal, 24)

                // Основные кнопки управления
                HStack(spacing: 24) {
                    // Кнопка "Предыдущий трек"
                    Button {
                        player.playPrevious()
                    } label: {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.lmTextPrimary)
                            .frame(width: 50, height: 50)
                    }
                    
                    // Кнопка "Играть/Пауза"
                    Button {
                        player.togglePlayPause()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 34))
                            .foregroundColor(.lmBackground)
                            .frame(width: 74, height: 74)
                            .background(Circle().fill(Color.lmLemon))
                    }
                    
                    // Кнопка "Следующий трек"
                    Button {
                        player.playNext()
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.lmTextPrimary)
                            .frame(width: 50, height: 50)
                    }
                }
                .padding(.top, 8)
                
                // Дополнительные кнопки: Shuffle и Repeat
                HStack(spacing: 80) {
                    // Кнопка "Shuffle"
                    Button {
                        player.toggleShuffle()
                    } label: {
                        Image(systemName: player.isShuffleEnabled ? "shuffle.circle.fill" : "shuffle")
                            .font(.system(size: 24))
                            .foregroundColor(player.isShuffleEnabled ? .lmLemon : .lmTextSecondary)
                            .frame(width: 44, height: 44)
                    }
                    
                    // Кнопка "Repeat"
                    Button {
                        player.toggleRepeat()
                    } label: {
                        Image(systemName: player.isRepeatEnabled ? "repeat.1.circle.fill" : "repeat")
                            .font(.system(size: 24))
                            .foregroundColor(player.isRepeatEnabled ? .lmLemon : .lmTextSecondary)
                            .frame(width: 44, height: 44)
                    }
                }
                .padding(.top, 12)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(Color.lmBackground.ignoresSafeArea())
    }

    private func formatted(_ time: TimeInterval) -> String {
        guard time.isFinite, !time.isNaN else { return "0:00" }
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
