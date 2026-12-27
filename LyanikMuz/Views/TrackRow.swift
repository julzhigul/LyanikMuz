import SwiftUI

struct TrackRow: View {
    let track: Track
    var queue: [Track] = [] // Очередь треков для воспроизведения

    @EnvironmentObject var library: LibraryStore
    @EnvironmentObject var player: AudioPlayerManager

    @State private var showAddToPlaylist = false
    @State private var showDeleteConfirm = false
    @State private var showRename = false
    @State private var editedTitle = ""
    @State private var editedArtist = ""

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(image: library.artworkImage(for: track), size: 48, cornerRadius: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(track.artist) – \(track.title)")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.lmTextPrimary)
                    .lineLimit(1)
            }

            Spacer()

            Menu {
                Button {
                    showAddToPlaylist = true
                } label: {
                    Label("Добавить в плейлист", systemImage: "text.badge.plus")
                }
                Button {
                    editedTitle = track.title
                    editedArtist = track.artist
                    showRename = true
                } label: {
                    Label("Переименовать", systemImage: "pencil")
                }
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("Удалить из скачанных", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(.lmTextSecondary)
                    .padding(8)
                    .contentShape(Rectangle())
            }
        }
        .padding(10)
        .lmCard()
        .contentShape(Rectangle())
        .onTapGesture {
            // Если есть очередь, передаём её; иначе играем один трек
            if !queue.isEmpty {
                player.play(track: track, from: queue, fileURL: library.fileURL(for: track))
            } else {
                player.play(track: track, fileURL: library.fileURL(for: track))
            }
        }
        .sheet(isPresented: $showAddToPlaylist) {
            AddToPlaylistView(track: track)
        }
        .confirmationDialog(
            "Вы уверены, что хотите удалить этот трек из скачанных?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Да, удалить", role: .destructive) {
                library.deleteTrack(track)
            }
            Button("Нет", role: .cancel) {}
        } message: {
            Text("Трек будет удалён с вашего устройства. Это действие нельзя отменить.")
        }
        .sheet(isPresented: $showRename) {
            RenameTrackView(
                title: $editedTitle,
                artist: $editedArtist,
                onSave: {
                    library.renameTrack(track, newTitle: editedTitle, newArtist: editedArtist)
                    showRename = false
                },
                onCancel: { showRename = false }
            )
        }
    }
}

struct RenameTrackView: View {
    @Binding var title: String
    @Binding var artist: String
    var onSave: () -> Void
    var onCancel: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Название трека")
                        .font(.footnote)
                        .foregroundColor(.lmTextSecondary)
                    TextField("Название", text: $title)
                        .padding(12)
                        .background(Color.lmSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .foregroundColor(.lmTextPrimary)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Исполнитель")
                        .font(.footnote)
                        .foregroundColor(.lmTextSecondary)
                    TextField("Исполнитель", text: $artist)
                        .padding(12)
                        .background(Color.lmSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .foregroundColor(.lmTextPrimary)
                }

                Spacer()
            }
            .padding(16)
            .background(Color.lmBackground.ignoresSafeArea())
            .navigationTitle("Переименовать трек")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { onCancel() }
                        .foregroundColor(.lmTextSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { onSave() }
                        .foregroundColor(.lmLemon)
                }
            }
        }
    }
}
