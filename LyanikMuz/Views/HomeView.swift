import SwiftUI
import UniformTypeIdentifiers

struct HomeView: View {
    @EnvironmentObject var library: LibraryStore
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var authManager: AuthenticationManager

    @State private var searchText = ""
    @State private var showImporter = false
    @State private var showArtistSheet = false
    @State private var showUploadNotice = false
    @State private var showAppleMusicInfo = false
    @State private var showProfileSheet = false
    @State private var showLogoutConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                searchBar

                if !searchText.trimmingCharacters(in: .whitespaces).isEmpty {
                    searchResultsSection
                } else {
                    downloadedSection
                    if !library.playlists.isEmpty {
                        playlistsPreviewSection
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
        .background(Color.lmBackground.ignoresSafeArea())
        .safeAreaInset(edge: .top) {
            HStack(spacing: 6) {
                Image(systemName: "guitars")
                    .foregroundColor(.lmLilac)
                Text("LyanikMuz".uppercased())
                    .font(.system(size: 19, weight: .heavy, design: .rounded))
                    .foregroundColor(.lmLilac)
                Image(systemName: "cat")
                    .foregroundColor(.lmLilac)
                
                Spacer()
                
                // Меню аккаунта
                Menu {
                    Button {
                        showProfileSheet = true
                    } label: {
                        Label("Мой аккаунт", systemImage: "person.circle")
                    }
                    
                    Button(role: .destructive) {
                        showLogoutConfirm = true
                    } label: {
                        Label("Выйти из аккаунта", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                } label: {
                    Image(systemName: "chevron.down.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.lmLilac)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 4)
            .background(Color.lmBackground)
        }
        .navigationBarHidden(true)
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.audio, .mp3, .mpeg4Audio, .wav],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                library.importTracks(from: urls)
            case .failure(let error):
                library.lastError = error.localizedDescription
            }
        }
        .sheet(isPresented: $showArtistSheet) {
            ArtistFilterView()
        }
        .sheet(isPresented: $showProfileSheet) {
            ProfileView()
        }
        .alert("Добавление трека", isPresented: $showUploadNotice) {
            Button("Понятно") { showImporter = true }
        } message: {
            Text("Вы можете добавить в LyanikMuz любой аудиофайл со своего iPhone. Файл останется в приложении и будет доступен офлайн.")
        }
        .sheet(isPresented: $showAppleMusicInfo) {
            AppleMusicInfoView()
        }
        .confirmationDialog("Действительно хотите выйти?", isPresented: $showLogoutConfirm, titleVisibility: .visible) {
            Button("Да", role: .destructive) {
                authManager.signOut()
            }
            Button("Нет", role: .cancel) { }
        } message: {
            Text("Вы будете возвращены на экран входа")
        }
    }

    // MARK: - Поиск + меню действий

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.lmTextSecondary)
                TextField("Какой трек хотите найти?", text: $searchText)
                    .foregroundColor(.lmTextPrimary)
                    .autocorrectionDisabled()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color.lmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Menu {
                Button {
                    showUploadNotice = true
                } label: {
                    Label("Загрузить трек", systemImage: "arrow.down.circle")
                }
                Button {
                    showArtistSheet = true
                } label: {
                    Label("Сформировать по исполнителю", systemImage: "person.crop.circle")
                }
                Button {
                    showAppleMusicInfo = true
                } label: {
                    Label("Найти в Apple Music", systemImage: "music.note.list")
                }
            } label: {
                Image(systemName: "ellipsis.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.lmLilac)
            }
        }
    }

    // MARK: - Результаты поиска

    private var searchResultsSection: some View {
        let results = library.tracks(matching: searchText)
        return VStack(alignment: .leading, spacing: 12) {
            Text("Результаты поиска")
                .font(.headline)
                .foregroundColor(.lmTextPrimary)

            if results.isEmpty {
                Text("Ничего не найдено в вашей библиотеке.")
                    .foregroundColor(.lmTextSecondary)
                    .font(.subheadline)
            } else {
                VStack(spacing: 10) {
                    ForEach(results) { track in
                        TrackRow(track: track, queue: results)
                    }
                }
            }
        }
    }

    // MARK: - Скачанные треки

    private var downloadedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Скачанные треки")
                .font(.headline)
                .foregroundColor(.lmTextPrimary)

            if library.recentTracks.isEmpty {
                emptyLibraryPlaceholder
            } else {
                VStack(spacing: 10) {
                    ForEach(library.recentTracks) { track in
                        TrackRow(track: track, queue: library.recentTracks)
                    }
                }

                NavigationLink {
                    FullDownloadedTracksView()
                } label: {
                    HStack {
                        Text("В раздел")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.lmLemon)
                    .padding(.vertical, 8)
                }
            }
        }
    }

    private var emptyLibraryPlaceholder: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Пока пусто")
                .foregroundColor(.lmTextPrimary)
                .font(.subheadline.weight(.medium))
            Text("Нажмите на значок рядом с поиском, чтобы добавить свой первый трек.")
                .foregroundColor(.lmTextSecondary)
                .font(.footnote)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .lmCard()
    }

    // MARK: - Превью плейлистов

    private var playlistsPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Плейлисты")
                    .font(.headline)
                    .foregroundColor(.lmTextPrimary)
                Spacer()
                NavigationLink("Все") { PlaylistsView() }
                    .foregroundColor(.lmLemon)
                    .font(.subheadline)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(library.playlists) { playlist in
                        NavigationLink {
                            PlaylistDetailView(playlist: playlist)
                        } label: {
                            PlaylistCard(playlist: playlist)
                        }
                    }
                }
            }
        }
    }
}

struct PlaylistCard: View {
    let playlist: Playlist
    @EnvironmentObject var library: LibraryStore

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ArtworkView(image: library.coverImage(for: playlist), size: 110, cornerRadius: 14)
            Text(playlist.name)
                .font(.footnote.weight(.medium))
                .foregroundColor(.lmTextPrimary)
                .lineLimit(1)
                .frame(width: 110, alignment: .leading)
        }
    }
}
