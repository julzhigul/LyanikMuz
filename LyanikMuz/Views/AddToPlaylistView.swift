import SwiftUI

struct AddToPlaylistView: View {
    let track: Track
    @EnvironmentObject var library: LibraryStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Button {
                    let playlist = library.createPlaylist()
                    library.add(track: track, to: playlist)
                    dismiss()
                } label: {
                    Label("Создать новый плейлист", systemImage: "plus.circle.fill")
                        .foregroundColor(.lmLemon)
                }
                .listRowBackground(Color.lmSurface)

                ForEach(library.playlists) { playlist in
                    Button {
                        library.add(track: track, to: playlist)
                        dismiss()
                    } label: {
                        HStack {
                            ArtworkView(image: library.coverImage(for: playlist), size: 36, cornerRadius: 8)
                            Text(playlist.name)
                                .foregroundColor(.lmTextPrimary)
                            Spacer()
                            if playlist.trackIDs.contains(track.id) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.lmLilac)
                            }
                        }
                    }
                    .listRowBackground(Color.lmSurface)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lmBackground.ignoresSafeArea())
            .navigationTitle("Добавить в плейлист")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(.lmLemon)
                }
            }
        }
    }
}
