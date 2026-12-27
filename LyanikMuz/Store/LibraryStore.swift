import Foundation
import AVFoundation
import UIKit
import Combine

/// Управляет локальной библиотекой пользователя: треки, плейлисты, файлы на диске.
/// Важно: приложение НЕ скачивает и не хранит чужой контент из внешних каталогов —
/// пользователь сам добавляет собственные аудиофайлы через системный выбор файлов.
@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var tracks: [Track] = []
    @Published private(set) var playlists: [Playlist] = []
    @Published var lastError: String?
    @Published var analytics: UserAnalytics = UserAnalytics()

    private let fileManager = FileManager.default

    private var documentsURL: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    private var tracksDirectory: URL { documentsURL.appendingPathComponent("Tracks", isDirectory: true) }
    private var artworkDirectory: URL { documentsURL.appendingPathComponent("Artwork", isDirectory: true) }
    private var libraryFileURL: URL { documentsURL.appendingPathComponent("library.json") }

    init() {
        createDirectoriesIfNeeded()
        load()
    }

    // MARK: - Публичные вычисляемые выборки

    var recentTracks: [Track] {
        Array(tracks.sorted(by: { $0.dateAdded > $1.dateAdded }).prefix(5))
    }

    func tracks(matching searchText: String) -> [Track] {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return tracks }
        let query = searchText.lowercased()
        return tracks.filter {
            $0.title.lowercased().contains(query) || $0.artist.lowercased().contains(query)
        }
    }

    func tracks(byArtist artist: String) -> [Track] {
        let query = artist.trimmingCharacters(in: .whitespaces).lowercased()
        guard !query.isEmpty else { return [] }
        return tracks.filter { $0.artist.lowercased().contains(query) }
    }

    func artworkImage(for track: Track) -> UIImage? {
        guard let name = track.artworkFileName else { return nil }
        let url = artworkDirectory.appendingPathComponent(name)
        return UIImage(contentsOfFile: url.path)
    }

    func fileURL(for track: Track) -> URL {
        tracksDirectory.appendingPathComponent(track.fileName)
    }
    
    // MARK: - Analytics
    
    func recordTrackPlay(_ track: Track, duration: TimeInterval) {
        analytics.recordPlay(trackID: track.id, artist: track.artist, durationSeconds: duration)
        save()
    }

    // MARK: - Импорт треков пользователя

    /// Импортирует аудиофайлы, выбранные пользователем через UIDocumentPicker/fileImporter.
    /// Копирует их в песочницу приложения и вытаскивает метаданные (название, исполнитель, обложка).
    func importTracks(from urls: [URL]) {
        for sourceURL in urls {
            let didStartAccessing = sourceURL.startAccessingSecurityScopedResource()
            defer { if didStartAccessing { sourceURL.stopAccessingSecurityScopedResource() } }

            let ext = sourceURL.pathExtension.isEmpty ? "m4a" : sourceURL.pathExtension
            let storedFileName = "\(UUID().uuidString).\(ext)"
            let destinationURL = tracksDirectory.appendingPathComponent(storedFileName)

            do {
                if fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.removeItem(at: destinationURL)
                }
                try fileManager.copyItem(at: sourceURL, to: destinationURL)
            } catch {
                lastError = "Не удалось скопировать файл: \(error.localizedDescription)"
                continue
            }

            extractMetadata(from: destinationURL) { [weak self] title, artist, artworkData in
                guard let self else { return }
                var artworkFileName: String?
                if let artworkData {
                    let artName = "\(UUID().uuidString).jpg"
                    let artURL = self.artworkDirectory.appendingPathComponent(artName)
                    try? artworkData.write(to: artURL)
                    artworkFileName = artName
                }

                let fallbackTitle = sourceURL.deletingPathExtension().lastPathComponent
                let track = Track(
                    title: title?.isEmpty == false ? title! : fallbackTitle,
                    artist: artist?.isEmpty == false ? artist! : "Неизвестный исполнитель",
                    fileName: storedFileName,
                    artworkFileName: artworkFileName
                )

                Task { @MainActor in
                    self.tracks.append(track)
                    self.save()
                }
            }
        }
    }

    private func extractMetadata(from url: URL, completion: @escaping (String?, String?, Data?) -> Void) {
        let asset = AVURLAsset(url: url)
        Task {
            var title: String?
            var artist: String?
            var artworkData: Data?
            if let items = try? await asset.load(.commonMetadata) {
                for item in items {
                    guard let key = item.commonKey else { continue }
                    switch key {
                    case .commonKeyTitle:
                        title = try? await item.load(.stringValue)
                    case .commonKeyArtist:
                        artist = try? await item.load(.stringValue)
                    case .commonKeyArtwork:
                        artworkData = try? await item.load(.dataValue)
                    default:
                        break
                    }
                }
            }
            completion(title, artist, artworkData)
        }
    }
    // MARK: - Переименование трека

    func renameTrack(_ track: Track, newTitle: String, newArtist: String) {
        guard let index = tracks.firstIndex(where: { $0.id == track.id }) else { return }
        let trimmedTitle = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedArtist = newArtist.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTitle.isEmpty {
            tracks[index].title = trimmedTitle
        }
        if !trimmedArtist.isEmpty {
            tracks[index].artist = trimmedArtist
        }
        save()
    }
    
    // MARK: - Удаление трека

    func deleteTrack(_ track: Track) {
        let url = fileURL(for: track)
        try? fileManager.removeItem(at: url)
        if let artName = track.artworkFileName {
            try? fileManager.removeItem(at: artworkDirectory.appendingPathComponent(artName))
        }
        tracks.removeAll { $0.id == track.id }
        for index in playlists.indices {
            playlists[index].trackIDs.removeAll { $0 == track.id }
        }
        save()
    }

    // MARK: - Плейлисты

    @discardableResult
    func createPlaylist() -> Playlist {
        let playlist = Playlist(name: "Плейлист № \(playlists.count + 1)")
        playlists.append(playlist)
        save()
        return playlist
    }
    
    /// Импортировать плейлист по ссылке
    func importPlaylist(from shareableLink: String) -> (success: Bool, trackMetadata: [TrackMetadata]?) {
        guard let result = Playlist.from(shareableLink: shareableLink) else {
            lastError = "Неверная ссылка на плейлист"
            return (false, nil)
        }
        
        let (newPlaylist, trackMetadata) = result
        
        // Проверяем, не существует ли уже плейлист с таким ID
        if playlists.contains(where: { $0.id == newPlaylist.id }) {
            lastError = "Этот плейлист уже добавлен в вашу библиотеку"
            return (false, nil)
        }
        
        // Добавляем плейлист
        playlists.append(newPlaylist)
        save()
        
        return (true, trackMetadata.isEmpty ? nil : trackMetadata)
    }
    
    /// Генерирует ссылку для шаринга плейлиста с треками
    func generateShareLink(for playlist: Playlist) -> String {
        let playlistTracks = tracks(in: playlist)
        let metadata = playlistTracks.map { TrackMetadata(from: $0) }
        return playlist.shareableLinkWithTracks(trackMetadata: metadata)
    }

    func add(track: Track, to playlist: Playlist) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        if !playlists[index].trackIDs.contains(track.id) {
            playlists[index].trackIDs.append(track.id)
            save()
        }
    }

    func remove(track: Track, from playlist: Playlist) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[index].trackIDs.removeAll { $0 == track.id }
        save()
    }

    func rename(playlist: Playlist, to newName: String) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[index].name = newName
        save()
    }

    func setCover(for playlist: Playlist, image: UIImage) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        guard let data = image.jpegData(compressionQuality: 0.85) else { return }
        let name = "\(UUID().uuidString).jpg"
        let url = artworkDirectory.appendingPathComponent(name)
        try? data.write(to: url)
        playlists[index].coverFileName = name
        save()
    }

    func coverImage(for playlist: Playlist) -> UIImage? {
        guard let name = playlist.coverFileName else { return nil }
        return UIImage(contentsOfFile: artworkDirectory.appendingPathComponent(name).path)
    }

    func tracks(in playlist: Playlist) -> [Track] {
        playlist.trackIDs.compactMap { id in tracks.first(where: { $0.id == id }) }
    }
    
    /// Удалить плейлист
    func deletePlaylist(_ playlist: Playlist) {
        // Удаляем обложку плейлиста, если она есть
        if let coverName = playlist.coverFileName {
            let coverURL = artworkDirectory.appendingPathComponent(coverName)
            try? fileManager.removeItem(at: coverURL)
        }
        
        // Удаляем плейлист из массива
        playlists.removeAll { $0.id == playlist.id }
        save()
    }

    // MARK: - Персистентность

    private func createDirectoriesIfNeeded() {
        for url in [tracksDirectory, artworkDirectory] {
            if !fileManager.fileExists(atPath: url.path) {
                try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
            }
        }
    }

    private struct LibrarySnapshot: Codable {
        var tracks: [Track]
        var playlists: [Playlist]
        var analytics: UserAnalytics
    }

    private func save() {
        let snapshot = LibrarySnapshot(tracks: tracks, playlists: playlists, analytics: analytics)
        do {
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: libraryFileURL, options: .atomic)
        } catch {
            lastError = "Не удалось сохранить библиотеку: \(error.localizedDescription)"
        }
    }

    private func load() {
        guard fileManager.fileExists(atPath: libraryFileURL.path) else { return }
        do {
            let data = try Data(contentsOf: libraryFileURL)
            let snapshot = try JSONDecoder().decode(LibrarySnapshot.self, from: data)
            self.tracks = snapshot.tracks
            self.playlists = snapshot.playlists
            self.analytics = snapshot.analytics
        } catch {
            lastError = "Не удалось загрузить библиотеку: \(error.localizedDescription)"
        }
    }
}

