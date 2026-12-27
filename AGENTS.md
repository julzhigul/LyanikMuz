# LyanikMuz — Структура проекта

## Общее описание
**LyanikMuz** — это iOS-приложение для управления персональной музыкальной библиотекой. Приложение позволяет пользователям добавлять собственные аудиофайлы, создавать плейлисты, прослушивать музыку и просматривать аналитику прослушиваний. Вся музыка хранится локально на устройстве пользователя.

### Технологический стек
- **Язык**: Swift
- **UI Framework**: SwiftUI
- **Аудио**: AVFoundation
- **Платформа**: iOS
- **Архитектура**: MVVM с использованием `@StateObject` и `@EnvironmentObject`

---

## Архитектура приложения

### Точка входа
- **`LyanikMuzApp.swift`** — главная структура приложения (`@main`)
  - Инициализирует три основных менеджера: `LibraryStore`, `AudioPlayerManager`, `AuthenticationManager`
  - Настраивает внешний вид навигации
  - Определяет корневую view в зависимости от статуса аутентификации

### Основные Views

#### Корневой уровень
- **`RootView.swift`** — главный контейнер приложения после аутентификации
  - Содержит `NavigationStack` с `HomeView`
  - Отображает мини-плеер (`MiniPlayerBar`) внизу экрана
  - Управляет показом полноэкранного плеера через `.sheet`

#### Экраны аутентификации
- **`AuthView.swift`** (195 строк) — экран входа/регистрации
- **`AuthenticationView`** — обёртка для `AuthView`

#### Основные экраны
- **`HomeView.swift`** (261 строка) — главный экран приложения
  - Отображает недавно добавленные треки
  - Показывает аналитику прослушиваний
  - Навигация к различным разделам приложения

- **`ProfileView.swift`** (267 строк) — профиль пользователя
  - Информация о пользователе
  - Настройки аккаунта
  - Статистика

- **`PlayerView.swift`** (122 строки) — полноэкранный аудиоплеер
  - Обложка трека
  - Управление воспроизведением
  - Прогресс-бар
  - Информация о треке

- **`PlaylistsView.swift`** (259 строк) — управление плейлистами
  - Список плейлистов
  - Создание и редактирование плейлистов
  - Добавление треков в плейлисты

#### Вспомогательные компоненты
- **`ArtworkView.swift`** (27 строк) — переиспользуемый компонент для отображения обложек
- **`MiniPlayerBar`** — компактный плеер внизу экрана (определён в `RootView.swift`)

---

## Модели данных

### Core Models
- **`Track.swift`** — модель музыкального трека
  ```swift
  struct Track: Identifiable, Codable, Equatable {
      let id: UUID
      var title: String
      var artist: String
      var fileName: String          // Имя файла в Documents/Tracks
      var artworkFileName: String?  // Имя обложки в Documents/Artwork
      var dateAdded: Date
  }
  ```

- **`Playlist.swift`** — модель плейлиста
  ```swift
  struct Playlist: Identifiable, Codable, Equatable {
      let id: UUID
      var name: String
      var trackIDs: [UUID]
      var coverFileName: String?
  }
  ```
  - Поддержка шаринга плейлистов через кастомные URL-схемы (`lmuz://`)
  - Методы для генерации и парсинга ссылок
  - Поддержка `TrackMetadata` для передачи информации о треках

- **`User.swift`** — модель пользователя
  ```swift
  struct User: Identifiable, Codable, Equatable {
      let id: UUID
      var name: String
      var email: String
      var avatarFileName: String?
      let dateCreated: Date
  }
  ```

---

## Менеджеры и сервисы

### LibraryStore (300 строк)
**Роль**: Центральное хранилище библиотеки пользователя

**Основные обязанности**:
- Управление треками и плейлистами
- Работа с файловой системой (Documents/Tracks, Documents/Artwork)
- Сохранение/загрузка данных библиотеки (library.json)
- Предоставление вычисляемых выборок (недавние треки, поиск)
- Аналитика прослушиваний (`UserAnalytics`)

**Ключевые методы**:
- `tracks(matching:)` — поиск треков
- `tracks(byArtist:)` — фильтрация по артисту
- `artworkImage(for:)` — получение обложки трека
- `fileURL(for:)` — получение URL аудиофайла
- `recordTrackPlay(_:duration:)` — запись статистики

**Хранилище**: 
- `/Documents/Tracks/` — аудиофайлы
- `/Documents/Artwork/` — обложки
- `/Documents/library.json` — метаданные библиотеки

---

### AudioPlayerManager (214 строк)
**Роль**: Управление воспроизведением аудио

**Основные возможности**:
- Воспроизведение, пауза, переключение треков
- Управление очередью воспроизведения
- Отслеживание прогресса воспроизведения
- Поддержка различных режимов повтора
- Интеграция с `AVFoundation`

**Published свойства**:
- `currentTrack: Track?`
- `isPlaying: Bool`
- `currentTime: TimeInterval`
- Другие состояния плеера

**Замыкания**:
- `getFileURL: ((Track) -> URL?)?` — получение URL файла
- `onTrackFinished: ((Track, TimeInterval) -> Void)?` — коллбэк при завершении трека

---

### AuthenticationManager (259 строк)
**Роль**: Управление аутентификацией пользователя

**Функциональность**:
- Вход и регистрация
- Хранение сессии пользователя
- Управление состоянием аутентификации
- Локальное хранение данных пользователя

**Published свойства**:
- `isAuthenticated: Bool`
- `currentUser: User?`

---

## Дизайн-система

### Colors.swift (30 строк)
Определяет цветовую схему приложения:
- `lmBackground` — основной фон
- `lmSurfaceAlt` — альтернативная поверхность
- `lmLemon` — акцентный жёлтый цвет
- `lmLilac` — вторичный акцентный цвет (сиреневый)
- `lmTextPrimary` — основной цвет текста

### Шрифты
- **Семейство**: AvenirNext
- **Начертания**: Bold, Heavy, Medium
- Используется в навигационных заголовках

---

## Файловая структура

```
LyanikMuz/
├── App/
│   └── LyanikMuzApp.swift          # Точка входа
│
├── Views/
│   ├── RootView.swift              # Корневой контейнер
│   ├── HomeView.swift              # Главный экран
│   ├── PlayerView.swift            # Полноэкранный плеер
│   ├── PlaylistsView.swift         # Управление плейлистами
│   ├── ProfileView.swift           # Профиль пользователя
│   ├── AuthView.swift              # Аутентификация
│   └── Components/
│       └── ArtworkView.swift       # Компонент обложки
│
├── Models/
│   ├── Track.swift                 # Модель трека
│   ├── Playlist.swift              # Модель плейлиста
│   └── User.swift                  # Модель пользователя
│
├── Managers/
│   ├── LibraryStore.swift          # Библиотека треков
│   ├── AudioPlayerManager.swift    # Аудиоплеер
│   └── AuthenticationManager.swift # Аутентификация
│
└── Resources/
    └── Colors.swift                # Цветовая схема
```

---

## Поток данных

### Environment Objects
Основные менеджеры передаются через SwiftUI Environment:
```swift
.environmentObject(library: LibraryStore)
.environmentObject(player: AudioPlayerManager)
.environmentObject(authManager: AuthenticationManager)
```

### Взаимодействие компонентов

1. **LyanikMuzApp** создаёт все менеджеры как `@StateObject`
2. Менеджеры прокидываются вниз через `.environmentObject()`
3. Views получают доступ через `@EnvironmentObject`
4. Плеер получает данные от библиотеки через замыкания:
   ```swift
   player.getFileURL = { track in library.fileURL(for: track) }
   player.onTrackFinished = { track, duration in library.recordTrackPlay(track, duration: duration) }
   ```

---

## Ключевые особенности

### 🎵 Локальное хранение
- Все аудиофайлы хранятся в Documents/Tracks
- Метаданные хранятся в JSON (library.json)
- Приложение **НЕ** скачивает контент из внешних источников
- Пользователь сам добавляет свои файлы

### 📊 Аналитика
- Отслеживание прослушиваний (`UserAnalytics`)
- Запись времени прослушивания каждого трека
- Статистика в профиле

### 🎨 Дизайн
- Тёмная тема (`.preferredColorScheme(.dark)`)
- Кастомная цветовая схема (лимонный + сиреневый)
- Шрифт AvenirNext
- Rounded corners и тени

### 🔐 Аутентификация
- Локальная система аутентификации
- Разделение UI для залогиненных/незалогиненных пользователей

### 🔗 Шаринг плейлистов
- Кастомная URL-схема: `lmuz://`
- Поддержка двух форматов ссылок:
  - Простая: только ID и название
  - Полная: с метаданными треков (base64-encoded JSON)

---

## Технические детали

### Concurrency
- `@MainActor` для `LibraryStore` — все операции на main thread
- SwiftUI автоматически управляет UI updates через `@Published`

### Персистентность
- JSON для метаданных (`Codable`)
- Файловая система для аудио и изображений
- Documents directory для пользовательских данных

### Audio
- `AVFoundation` для воспроизведения
- Поддержка стандартных аудиоформатов
- Извлечение метаданных из аудиофайлов

---

## Потенциальные улучшения

1. **CloudKit синхронизация** — синхронизация библиотеки между устройствами
2. **Эквалайзер** — настройка звука
3. **Lyrics** — отображение текстов песен
4. **Sleep Timer** — таймер сна
5. **CarPlay** — интеграция с автомобилем
6. **Widgets** — виджеты для главного экрана
7. **Siri/Shortcuts** — голосовое управление
8. **Apple Music/Spotify импорт** — импорт плейлистов

---

*Документация создана: 27 августа 2026*
