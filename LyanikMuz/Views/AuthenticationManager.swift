import Foundation
import AuthenticationServices
import SwiftUI
import Combine

@MainActor
final class AuthenticationManager: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    @Published var lastError: String?
    @Published var showRememberAccountDialog: Bool = false
    @Published var pendingUser: User? // Временный пользователь до подтверждения
    
    private let userDefaultsKey = "currentUserID"
    private let rememberAccountKey = "rememberAccount"
    
    init() {
        loadCurrentUser()
    }
    
    // MARK: - Email + Password Authentication
    
    func signUp(name: String, email: String, password: String) async -> Bool {
        // Валидация
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            lastError = "Введите имя"
            return false
        }
        
        guard isValidEmail(email) else {
            lastError = "Некорректный email"
            return false
        }
        
        guard password.count >= 6 else {
            lastError = "Пароль должен быть минимум 6 символов"
            return false
        }
        
        // Создаём пользователя
        let user = User(name: name, email: email)
        
        // Сохраняем пароль в Keychain (безопасное хранилище)
        savePasswordToKeychain(email: email, password: password)
        
        // Показываем диалог "Запомнить аккаунт?"
        pendingUser = user
        isAuthenticated = true
        currentUser = user
        showRememberAccountDialog = true
        
        return true
    }
    
    func confirmRememberAccount(remember: Bool) {
        guard let user = pendingUser else { return }
        
        if remember {
            // Сохраняем пользователя
            saveCurrentUser(user)
            UserDefaults.standard.set(true, forKey: rememberAccountKey)
        } else {
            // Не сохраняем, только текущая сессия
            UserDefaults.standard.set(false, forKey: rememberAccountKey)
        }
        
        pendingUser = nil
        showRememberAccountDialog = false
    }
    
    func signIn(email: String, password: String) async -> Bool {
        guard isValidEmail(email) else {
            lastError = "Некорректный email"
            return false
        }
        
        // Проверяем пароль из Keychain
        guard let savedPassword = getPasswordFromKeychain(email: email),
              savedPassword == password else {
            lastError = "Неверный email или пароль"
            return false
        }
        
        // Загружаем пользователя по email
        if let userID = UserDefaults.standard.string(forKey: "user_\(email)"),
           let uuid = UUID(uuidString: userID),
           let userData = UserDefaults.standard.data(forKey: "userData_\(uuid)"),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            currentUser = user
            isAuthenticated = true
            UserDefaults.standard.set(user.id.uuidString, forKey: userDefaultsKey)
            return true
        }
        
        lastError = "Пользователь не найден"
        return false
    }
    
    // MARK: - Apple Sign In
    
    func signInWithApple(authorization: ASAuthorization) async -> Bool {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            lastError = "Ошибка авторизации через Apple"
            return false
        }
        
        let userID = appleIDCredential.user
        let email = appleIDCredential.email ?? "apple_\(userID)@privaterelay.appleid.com"
        let fullName = appleIDCredential.fullName
        let name = [fullName?.givenName, fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
        
        let userName = name.isEmpty ? "Пользователь" : name
        
        // Проверяем, есть ли уже пользователь с таким Apple ID
        if let existingUserID = UserDefaults.standard.string(forKey: "appleID_\(userID)"),
           let uuid = UUID(uuidString: existingUserID),
           let userData = UserDefaults.standard.data(forKey: "userData_\(uuid)"),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            // Пользователь уже существует
            currentUser = user
            isAuthenticated = true
            UserDefaults.standard.set(user.id.uuidString, forKey: userDefaultsKey)
            return true
        }
        
        // Создаём нового пользователя
        let user = User(name: userName, email: email)
        currentUser = user
        isAuthenticated = true
        
        // Сохраняем связь Apple ID -> User ID
        UserDefaults.standard.set(user.id.uuidString, forKey: "appleID_\(userID)")
        saveCurrentUser(user)
        
        return true
    }
    
    // MARK: - Sign Out
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }
    
    // MARK: - Update Profile
    
    func updateProfile(name: String?, avatarImage: UIImage?) {
        guard var user = currentUser else { return }
        
        if let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty {
            user.name = name
        }
        
        if let image = avatarImage {
            let fileName = "\(user.id.uuidString)_avatar.jpg"
            if let data = image.jpegData(compressionQuality: 0.8) {
                let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                    .appendingPathComponent("Avatars", isDirectory: true)
                
                try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                try? data.write(to: url.appendingPathComponent(fileName))
                user.avatarFileName = fileName
            }
        }
        
        currentUser = user
        saveCurrentUser(user)
    }
    
    func getAvatarImage() -> UIImage? {
        guard let fileName = currentUser?.avatarFileName else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Avatars", isDirectory: true)
            .appendingPathComponent(fileName)
        return UIImage(contentsOfFile: url.path)
    }
    
    func deleteAvatar() {
        guard var user = currentUser else { return }
        
        // Удаляем файл аватара
        if let fileName = user.avatarFileName {
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Avatars", isDirectory: true)
                .appendingPathComponent(fileName)
            try? FileManager.default.removeItem(at: url)
        }
        
        // Убираем ссылку на файл
        user.avatarFileName = nil
        currentUser = user
        saveCurrentUser(user)
    }
    
    // MARK: - Private Helpers
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func saveCurrentUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: "userData_\(user.id.uuidString)")
            UserDefaults.standard.set(user.id.uuidString, forKey: userDefaultsKey)
            UserDefaults.standard.set(user.id.uuidString, forKey: "user_\(user.email)")
        }
    }
    
    private func loadCurrentUser() {
        guard let userIDString = UserDefaults.standard.string(forKey: userDefaultsKey),
              let userID = UUID(uuidString: userIDString),
              let userData = UserDefaults.standard.data(forKey: "userData_\(userID)"),
              let user = try? JSONDecoder().decode(User.self, from: userData) else {
            return
        }
        
        currentUser = user
        isAuthenticated = true
    }
    
    // MARK: - Keychain (безопасное хранение паролей)
    
    private func savePasswordToKeychain(email: String, password: String) {
        let data = Data(password.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    private func getPasswordFromKeychain(email: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let password = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return password
    }
}
