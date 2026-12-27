import SwiftUI
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var library: LibraryStore
    
    @Environment(\.dismiss) var dismiss

    @State private var isEditingProfile = false
    @State private var editedName = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showDeleteAvatarConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Аватар
                    VStack(spacing: 16) {
                        ZStack {
                            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                ZStack {
                                    if let avatarImage = authManager.getAvatarImage() {
                                        Image(uiImage: avatarImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 120, height: 120)
                                            .clipShape(Circle())
                                    } else {
                                        // Дефолтный аватар с котом
                                        Circle()
                                            .fill(Color.lmLilac.opacity(0.2))
                                            .frame(width: 120, height: 120)
                                            .overlay {
                                                Image(systemName: "cat.fill")
                                                    .font(.system(size: 50))
                                                    .foregroundColor(.lmLilac)
                                            }
                                    }
                                    
                                    // Индикатор редактирования
                                    Circle()
                                        .fill(Color.lmSurface)
                                        .frame(width: 36, height: 36)
                                        .overlay {
                                            Image(systemName: "camera.fill")
                                                .font(.system(size: 16))
                                                .foregroundColor(.lmTextPrimary)
                                        }
                                        .offset(x: 40, y: 40)
                                }
                            }
                            .onChange(of: selectedPhoto) { newItem in
                                Task {
                                    if let newItem = newItem,
                                       let data = try? await newItem.loadTransferable(type: Data.self),
                                       let image = UIImage(data: data) {
                                        authManager.updateProfile(name: nil, avatarImage: image)
                                    }
                                }
                            }
                            
                            // Кнопка удаления аватара (показываем только если есть фото)
                            if authManager.getAvatarImage() != nil {
                                Button {
                                    showDeleteAvatarConfirm = true
                                } label: {
                                    Circle()
                                        .fill(Color.red)
                                        .frame(width: 36, height: 36)
                                        .overlay {
                                            Image(systemName: "trash.fill")
                                                .font(.system(size: 16))
                                                .foregroundColor(.white)
                                        }
                                }
                                .offset(x: -40, y: 40)
                            }
                        }
                        
                        if let user = authManager.currentUser {
                            if isEditingProfile {
                                HStack {
                                    TextField("Имя", text: $editedName)
                                        .font(.title2.weight(.semibold))
                                        .foregroundColor(.lmTextPrimary)
                                        .multilineTextAlignment(.center)
                                        .padding(8)
                                        .background(Color.lmSurface)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    
                                    Button("Готово") {
                                        authManager.updateProfile(name: editedName, avatarImage: nil)
                                        isEditingProfile = false
                                    }
                                    .foregroundColor(.lmLemon)
                                }
                                .padding(.horizontal, 40)
                            } else {
                                Button {
                                    editedName = user.name
                                    isEditingProfile = true
                                } label: {
                                    HStack(spacing: 6) {
                                        Text(user.name)
                                            .font(.title2.weight(.semibold))
                                            .foregroundColor(.lmTextPrimary)
                                        Image(systemName: "pencil")
                                            .font(.footnote)
                                            .foregroundColor(.lmTextSecondary)
                                    }
                                }
                            }
                            
                            Text(user.email)
                                .font(.subheadline)
                                .foregroundColor(.lmTextSecondary)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Аналитика
                    VStack(spacing: 16) {
                        Text("Моя статистика")
                            .font(.headline)
                            .foregroundColor(.lmTextPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Общая статистика
                        HStack(spacing: 20) {
                            AnalyticsCard(
                                icon: "music.note",
                                title: "Всего треков",
                                value: "\(library.tracks.count)"
                            )
                            
                            AnalyticsCard(
                                icon: "clock.fill",
                                title: "Минут прослушано",
                                value: "\(library.analytics.totalListeningMinutes)"
                            )
                        }
                        
                        // Любимый трек месяца
                        if let favoriteTrack = library.analytics.favoriteTrackOfMonth(tracks: library.tracks) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Любимый трек месяца")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundColor(.lmTextSecondary)
                                
                                HStack(spacing: 12) {
                                    ArtworkView(image: library.artworkImage(for: favoriteTrack), size: 50, cornerRadius: 8)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(favoriteTrack.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.lmTextPrimary)
                                            .lineLimit(1)
                                        Text(favoriteTrack.artist)
                                            .font(.caption)
                                            .foregroundColor(.lmTextSecondary)
                                            .lineLimit(1)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "crown.fill")
                                        .foregroundColor(.lmLemon)
                                }
                                .padding(12)
                                .background(Color.lmSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                        
                        // Любимый исполнитель месяца
                        if let favoriteArtist = library.analytics.favoriteArtistOfMonth {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Любимый исполнитель месяца")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundColor(.lmTextSecondary)
                                
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color.lmLilac.opacity(0.2))
                                        .frame(width: 50, height: 50)
                                        .overlay {
                                            Image(systemName: "person.fill")
                                                .foregroundColor(.lmLilac)
                                        }
                                    
                                    Text(favoriteArtist)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(.lmTextPrimary)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.lmLemon)
                                }
                                .padding(12)
                                .background(Color.lmSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 100)
            }
            .background(Color.lmBackground.ignoresSafeArea())
            .navigationTitle("Мой аккаунт")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Назад")
                        }
                        .foregroundColor(.lmLilac)
                    }
                }
            }
            .confirmationDialog("Удалить фото?", isPresented: $showDeleteAvatarConfirm, titleVisibility: .visible) {
                Button("Удалить", role: .destructive) {
                    authManager.deleteAvatar()
                }
                Button("Отмена", role: .cancel) { }
            } message: {
                Text("Аватар вернётся к котику по умолчанию")
            }
        }
    }
}

// MARK: - Analytics Card

struct AnalyticsCard: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.lmLilac)
            
            Text(value)
                .font(.title.weight(.bold))
                .foregroundColor(.lmTextPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.lmTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.lmSurface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
