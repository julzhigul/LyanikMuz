import Foundation
import AVFoundation
import Combine

@MainActor
final class AudioPlayerManager: NSObject, ObservableObject {
    @Published var currentTrack: Track?
    @Published var isPlaying: Bool = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    
    // Новые свойства для управления очередью и режимами
    @Published var isShuffleEnabled: Bool = false
    @Published var isRepeatEnabled: Bool = false
    
    // Очередь треков и индекс текущего трека
    private var queue: [Track] = []
    private var originalQueue: [Track] = [] // Сохраняем оригинальный порядок
    private var currentIndex: Int = 0
    
    // Замыкание для получения URL файла трека
    var getFileURL: ((Track) -> URL)?
    
    // Замыкание для записи статистики
    var onTrackFinished: ((Track, TimeInterval) -> Void)?

    private var player: AVAudioPlayer?
    private var timer: Timer?

    override init() {
        super.init()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    /// Воспроизвести трек с контекстом очереди
    func play(track: Track, from queue: [Track], fileURL: URL) {
        self.queue = queue
        self.originalQueue = queue
        
        // Находим индекс трека в очереди
        if let index = queue.firstIndex(where: { $0.id == track.id }) {
            currentIndex = index
        } else {
            currentIndex = 0
        }
        
        playTrackAtCurrentIndex(fileURL: fileURL)
    }
    
    /// Воспроизвести один трек (без очереди)
    func play(track: Track, fileURL: URL) {
        self.queue = [track]
        self.originalQueue = [track]
        self.currentIndex = 0
        playTrackAtCurrentIndex(fileURL: fileURL)
    }
    
    private func playTrackAtCurrentIndex(fileURL: URL) {
        guard currentIndex >= 0 && currentIndex < queue.count else { return }
        
        let track = queue[currentIndex]
        
        do {
            let newPlayer = try AVAudioPlayer(contentsOf: fileURL)
            newPlayer.delegate = self
            player = newPlayer
            currentTrack = track
            duration = newPlayer.duration
            newPlayer.play()
            isPlaying = true
            startTimer()
        } catch {
            print("Ошибка воспроизведения: \(error.localizedDescription)")
        }
    }

    func togglePlayPause() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func seek(to time: TimeInterval) {
        player?.currentTime = time
        currentTime = time
    }
    
    // MARK: - Управление очередью
    
    /// Переключиться на следующий трек
    func playNext() {
        guard !queue.isEmpty else { return }
        
        currentIndex += 1
        
        // Если дошли до конца очереди, начинаем сначала
        if currentIndex >= queue.count {
            currentIndex = 0
        }
        
        playCurrentTrack()
    }
    
    /// Переключиться на предыдущий трек
    func playPrevious() {
        guard !queue.isEmpty else { return }
        
        // Если трек играл больше 3 секунд, перематываем в начало
        if currentTime > 3.0 {
            seek(to: 0)
            return
        }
        
        currentIndex -= 1
        
        // Если ушли в отрицательный индекс, переходим в конец очереди
        if currentIndex < 0 {
            currentIndex = queue.count - 1
        }
        
        playCurrentTrack()
    }
    
    /// Включить/выключить случайный порядок
    func toggleShuffle() {
        isShuffleEnabled.toggle()
        
        if isShuffleEnabled {
            // Сохраняем текущий трек
            let currentTrack = queue[currentIndex]
            
            // Перемешиваем очередь
            queue.shuffle()
            
            // Находим новую позицию текущего трека
            if let newIndex = queue.firstIndex(where: { $0.id == currentTrack.id }) {
                currentIndex = newIndex
            }
        } else {
            // Возвращаем оригинальный порядок
            let currentTrack = queue[currentIndex]
            queue = originalQueue
            
            // Находим позицию текущего трека в оригинальной очереди
            if let newIndex = queue.firstIndex(where: { $0.id == currentTrack.id }) {
                currentIndex = newIndex
            }
        }
    }
    
    /// Включить/выключить повтор трека
    func toggleRepeat() {
        isRepeatEnabled.toggle()
    }
    
    private func playCurrentTrack() {
        guard currentIndex >= 0 && currentIndex < queue.count else { return }
        guard let getFileURL = getFileURL else { return }
        
        let track = queue[currentIndex]
        let fileURL = getFileURL(track)
        
        do {
            let newPlayer = try AVAudioPlayer(contentsOf: fileURL)
            newPlayer.delegate = self
            player = newPlayer
            currentTrack = track
            duration = newPlayer.duration
            currentTime = 0
            newPlayer.play()
            isPlaying = true
            startTimer()
        } catch {
            print("Ошибка воспроизведения: \(error.localizedDescription)")
        }
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let player = self.player else { return }
                self.currentTime = player.currentTime
            }
        }
    }
}

extension AudioPlayerManager: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            // Записываем статистику прослушивания
            if let track = self.currentTrack, flag {
                self.onTrackFinished?(track, self.duration)
            }
            
            if self.isRepeatEnabled {
                // Если включён повтор, проигрываем трек заново
                self.seek(to: 0)
                self.player?.play()
                self.isPlaying = true
            } else {
                // Иначе переходим к следующему треку
                self.playNext()
            }
        }
    }
}
