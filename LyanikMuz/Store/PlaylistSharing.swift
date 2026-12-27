import Foundation

// MARK: - Playlist Sharing Models

/// Метаданные трека для передачи в ссылке (без аудиофайла)
struct TrackMetadata: Codable, Equatable {
    let title: String
    let artist: String
    
    init(from track: Track) {
        self.title = track.title
        self.artist = track.artist
    }
}

/// Данные для шаринга плейлиста с треками
struct PlaylistShareData: Codable {
    let id: UUID
    let name: String
    let tracks: [TrackMetadata]
    
    init(id: UUID, name: String, tracks: [TrackMetadata]) {
        self.id = id
        self.name = name
        self.tracks = tracks
    }
}
