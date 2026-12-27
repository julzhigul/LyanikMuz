import Foundation

// MARK: - User Analytics

struct UserAnalytics: Codable {
    var totalListeningMinutes: Int = 0
    var trackPlayCounts: [UUID: Int] = [:] // trackID -> количество прослушиваний
    var artistPlayCounts: [String: Int] = [:] // artist -> количество прослушиваний
    var lastMonthStats: MonthlyStats?
    
    mutating func recordPlay(trackID: UUID, artist: String, durationSeconds: TimeInterval) {
        // Увеличиваем счётчик прослушиваний трека
        trackPlayCounts[trackID, default: 0] += 1
        
        // Увеличиваем счётчик прослушиваний исполнителя
        artistPlayCounts[artist, default: 0] += 1
        
        // Добавляем минуты
        totalListeningMinutes += Int(durationSeconds / 60)
    }
    
    func favoriteTrackOfMonth(tracks: [Track]) -> Track? {
        // Находим самый прослушиваемый трек за последний месяц
        let sortedTracks = trackPlayCounts.sorted { $0.value > $1.value }
        guard let topTrackID = sortedTracks.first?.key else { return nil }
        return tracks.first { $0.id == topTrackID }
    }
    
    var favoriteArtistOfMonth: String? {
        artistPlayCounts.sorted { $0.value > $1.value }.first?.key
    }
}

struct MonthlyStats: Codable {
    let month: String // "Январь 2026"
    let topTrackID: UUID?
    let topArtist: String?
    let minutesListened: Int
}
