import Foundation

/// Трек, добавленный самим пользователем в свою локальную библиотеку.
struct Track: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var artist: String
    /// Имя файла внутри Documents/Tracks — сам файл физически лежит на устройстве пользователя
    var fileName: String
    /// Имя файла обложки внутри Documents/Artwork, если есть
    var artworkFileName: String?
    var dateAdded: Date

    init(id: UUID = UUID(),
         title: String,
         artist: String,
         fileName: String,
         artworkFileName: String? = nil,
         dateAdded: Date = Date()) {
        self.id = id
        self.title = title
        self.artist = artist
        self.fileName = fileName
        self.artworkFileName = artworkFileName
        self.dateAdded = dateAdded
    }
}
