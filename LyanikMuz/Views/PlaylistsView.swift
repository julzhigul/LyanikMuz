import SwiftUI

struct PlaylistsView: View {
    @EnvironmentObject var library: LibraryStore
    
    @State private var showImportSheet = false
    @State private var importLink = ""
    @State private var showImportSuccess = false
    @State private var showImportError = false
    @State private var importedTrackMetadata: [TrackMetadata]?
    @State private var showTrackMetadataSheet = false

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(library.playlists) { playlist in
                    NavigationLink {
                        PlaylistDetailView(playlist: playlist)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            ArtworkView(image: library.coverImage(for: playlist), size: 160, cornerRadius: 16)
                                .frame(maxWidth: .infinity)
                            Text(playlist.name)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.lmTextPrimary)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 100)
        }
        .background(Color.lmBackground.ignoresSafeArea())
        .navigationTitle("Плейлисты")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        library.createPlaylist()
                    } label: {
                        Label("Создать плейлист", systemImage: "plus")
                    }
                    Button {
                        showImportSheet = true
                    } label: {
                        Label("Импортировать по ссылке", systemImage: "link")
                    }
                } label: {
                    Image(systemName: "plus")
                        .foregroundColor(.lmLemon)
                }
            }
        }
        .sheet(isPresented: $showImportSheet) {
            ImportPlaylistSheet(
                linkText: $importLink,
                onImport: {
                    let result = library.importPlaylist(from: importLink)
                    if result.success {
                        importedTrackMetadata = result.trackMetadata
                        showImportSheet = false
                        importLink = ""
                        
                        // Показываем разные алерты в зависимости от наличия треков
                        if importedTrackMetadata != nil {
                            showTrackMetadataSheet = true
                        } else {
                            showImportSuccess = true
                        }
                    } else {
                        showImportError = true
                    }
                },
                onCancel: {
                    showImportSheet = false
                    importLink = ""
                }
            )
        }
        .sheet(isPresented: $showTrackMetadataSheet) {
            if let metadata = importedTrackMetadata {
                ImportedTracksView(tracks: metadata)
            }
        }
        .alert("Плейлист импортирован", isPresented: $showImportSuccess) {
            Button("OK") { }
        } message: {
            Text("Плейлист успешно добавлен в вашу библиотеку!")
        }
        .alert("Ошибка импорта", isPresented: $showImportError) {
            Button("OK") { }
        } message: {
            Text(library.lastError ?? "Не удалось импортировать плейлист")
        }
    }
}

// MARK: - Import Playlist Sheet

struct ImportPlaylistSheet: View {
    @Binding var linkText: String
    let onImport: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("Вставьте ссылку на плейлист, которой с вами поделились")
                    .font(.subheadline)
                    .foregroundColor(.lmTextSecondary)
                
                TextField("lmuz://playlist/...", text: $linkText)
                    .padding(12)
                    .background(Color.lmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .foregroundColor(.lmTextPrimary)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                
                Button {
                    // Проверяем буфер обмена
                    if let clipboardString = UIPasteboard.general.string,
                       clipboardString.starts(with: "lmuz://") {
                        linkText = clipboardString
                    }
                } label: {
                    HStack {
                        Image(systemName: "doc.on.clipboard")
                        Text("Вставить из буфера обмена")
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.lmLilac)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    .background(Color.lmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color.lmBackground.ignoresSafeArea())
            .navigationTitle("Импорт плейлиста")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { onCancel() }
                        .foregroundColor(.lmTextSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Импортировать") { onImport() }
                        .foregroundColor(.lmLemon)
                        .disabled(linkText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
// MARK: - Imported Tracks View

struct ImportedTracksView: View {
    let tracks: [TrackMetadata]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Информационный блок
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.lmLemon)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Плейлист импортирован!")
                                    .font(.headline)
                                    .foregroundColor(.lmTextPrimary)
                                Text("Найдено треков: \(tracks.count)")
                                    .font(.subheadline)
                                    .foregroundColor(.lmTextSecondary)
                            }
                        }
                        
                        Text("Это список треков из плейлиста. Чтобы их слушать, вам нужно добавить аудиофайлы в свою библиотеку.")
                            .font(.footnote)
                            .foregroundColor(.lmTextSecondary)
                    }
                    .padding(16)
                    .background(Color.lmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    
                    // Список треков
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Треки в плейлисте")
                            .font(.headline)
                            .foregroundColor(.lmTextPrimary)
                        
                        VStack(spacing: 10) {
                            ForEach(Array(tracks.enumerated()), id: \.offset) { index, track in
                                TrackMetadataRow(track: track, number: index + 1)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.lmBackground.ignoresSafeArea())
            .navigationTitle("Треки плейлиста")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                        .foregroundColor(.lmLemon)
                }
            }
        }
    }
}

// MARK: - Track Metadata Row

struct TrackMetadataRow: View {
    let track: TrackMetadata
    let number: Int
    
    var body: some View {
        HStack(spacing: 12) {
            // Номер трека
            Text("\(number)")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.lmTextSecondary)
                .frame(width: 30, alignment: .center)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(track.artist) – \(track.title)")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.lmTextPrimary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Иконка музыки
            Image(systemName: "music.note")
                .foregroundColor(.lmTextSecondary)
                .font(.footnote)
        }
        .padding(12)
        .background(Color.lmSurface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

