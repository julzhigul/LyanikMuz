import Foundation
import UIKit

// MARK: - User Model

struct User: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var email: String
    var avatarFileName: String? // Локальное хранение аватара
    let dateCreated: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        email: String,
        avatarFileName: String? = nil,
        dateCreated: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.avatarFileName = avatarFileName
        self.dateCreated = dateCreated
    }
}
