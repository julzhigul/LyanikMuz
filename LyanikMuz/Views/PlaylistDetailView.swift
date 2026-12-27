import SwiftUI
import PhotosUI

struct PlaylistDetailView: View {
    let playlist: Playlist
    @EnvironmentObject var library: LibraryStore
    
    @Environment(\.dismiss) var dismiss

    @State private var isEditingName = false
    @State private var editedName = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showShareSheet = false
    @State private var showCopyAlert = false
    @State private var showDeleteConfirm = false

    private var currentPlaylist: Playlist {
        library.playlists.first(where: { $0.id == playlist.id }) ?? playlist
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    ArtworkView(image: library.coverImage(for: currentPlaylist), size: 160, cornerRadius: 20)
                }
                .onChange(of: selectedPhoto) { newItem in
                    Task {
                        if let newItem = newItem,
                           let data = try? await newItem.loadTransferable(type: Data.self),
                           let image = UIImage(data: data) {
                            library.setCover(for: currentPlaylist, image: image)
                        }
                    }
                }

                if isEditingName {
                    HStack {
                        TextField("Название плейлиста", text: $editedName)
                            .padding(10)
                            .background(Color.lmSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .foregroundColor(.lmTextPrimary)

                        Button("Готово") {
                            library.rename(playlist: currentPlaylist, to: editedName)
                            isEditingName = false
                        }
                        .foregroundColor(.lmLemon)
                    }
                } else {
                    Button {
                        editedName = currentPlaylist.name
                        isEditingName = true
                    } label: {
                        HStack(spacing: 6) {
                            Text(currentPlaylist.name)
                                .font(.title3.weight(.semibold))
                                .foregroundColor(.lmTextPrimary)
                            Image(systemName: "pencil")
                                .foregroundColor(.lmTextSecondary)
                                .font(.footnote)
                        }
                    }
                }
                
                let tracksInPlaylist = library.tracks(in: currentPlaylist)
                if tracksInPlaylist.isEmpty {
                    Text("В этом плейлисте пока нет треков.")
                        .foregroundColor(.lmTextSecondary)
                        .padding(.top, 20)
                } else {
                    VStack(spacing: 10) {
                        ForEach(tracksInPlaylist) { track in
                            TrackRow(track: track, queue: tracksInPlaylist)
                        }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 100)
        }
        .background(Color.lmBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        copyPlaylistLink()
                    } label: {
                        Label("Поделиться плейлистом", systemImage: "square.and.arrow.up")
                    }
                    
                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Label("Удалить плейлист", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.lmLilac)
                }
            }
        }
        .confirmationDialog(
            "Удалить плейлист?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Удалить", role: .destructive) {
                library.deletePlaylist(currentPlaylist)
                dismiss()
            }
            Button("Отмена", role: .cancel) { }
        } message: {
            Text("Плейлист «\(currentPlaylist.name)» будет удалён без возможности восстановления.")
        }
        .alert("Ссылка скопирована", isPresented: $showCopyAlert) {
            Button("OK") { }
        } message: {
            let tracksCount = library.tracks(in: currentPlaylist).count
            if tracksCount > 0 {
                Text("Ссылка на плейлист со списком \(tracksCount) треков скопирована в буфер обмена. Теперь вы можете отправить её другу!")
            } else {
                Text("Ссылка на плейлист скопирована в буфер обмена. Теперь вы можете отправить её другу!")
            }
        }
    }
    
    private func copyPlaylistLink() {
        let link = library.generateShareLink(for: currentPlaylist)
        UIPasteboard.general.string = link
        showCopyAlert = true
    }
}
