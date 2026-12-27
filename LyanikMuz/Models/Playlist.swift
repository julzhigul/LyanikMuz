import Foundation

struct Playlist: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var trackIDs: [UUID]
    /// Имя файла обложки, если пользователь её задал вручную
    var coverFileName: String?

    init(id: UUID = UUID(), name: String, trackIDs: [UUID] = [], coverFileName: String? = nil) {
        self.id = id
        self.name = name
        self.trackIDs = trackIDs
        self.coverFileName = coverFileName
    }
}
// MARK: - Playlist Sharing

extension Playlist {
    /// Генерирует простую ссылку для шаринга плейлиста (без треков)
    /// Формат: lmuz://playlist/{id}?name={encoded_name}
    var shareableLink: String {
        let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
        return "lmuz://playlist/\(id.uuidString)?name=\(encodedName)"
    }
    
    /// Генерирует полную ссылку с метаданными треков
    /// Формат: lmuz://playlist/{id}?data={base64_encoded_json}
    func shareableLinkWithTracks(trackMetadata: [TrackMetadata]) -> String {
        let shareData = PlaylistShareData(
            id: id,
            name: name,
            tracks: trackMetadata
        )
        
        guard let jsonData = try? JSONEncoder().encode(shareData) else {
            return shareableLink // Fallback к простой ссылке
        }
        
        let base64 = jsonData.base64EncodedString()
        guard let encodedData = base64.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return shareableLink
        }
        
        return "lmuz://playlist/\(id.uuidString)?data=\(encodedData)"
    }
    
    /// Создаёт плейлист из ссылки шаринга (простой или с данными)
    static func from(shareableLink: String) -> (playlist: Playlist, tracks: [TrackMetadata])? {
        guard let url = URL(string: shareableLink),
              url.scheme == "lmuz",
              url.host == "playlist",
              let idString = url.pathComponents.dropFirst().first,
              let id = UUID(uuidString: idString) else {
            return nil
        }
        
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        
        // Проверяем, есть ли полные данные
        if let dataParam = components?.queryItems?.first(where: { $0.name == "data" })?.value,
           let decodedData = Data(base64Encoded: dataParam),
           let shareData = try? JSONDecoder().decode(PlaylistShareData.self, from: decodedData) {
            // Полная ссылка с треками
            let playlist = Playlist(id: shareData.id, name: shareData.name)
            return (playlist, shareData.tracks)
        } else {
            // Простая ссылка без треков
            let name = components?.queryItems?.first(where: { $0.name == "name" })?.value ?? "Новый плейлист"
            let playlist = Playlist(id: id, name: name)
            return (playlist, [])
        }
    }
}

