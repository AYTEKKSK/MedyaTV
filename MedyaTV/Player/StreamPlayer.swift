import AVFoundation
import Combine
import MediaPlayer

/// Tek bir yayını oynatır. Sistem medya kontrolleri ile kilit ekranından,
/// kulaklıktan ve CarPlay ekranından kumanda edilebilir.
@MainActor
final class StreamPlayer: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published private(set) var currentChannel: Channel?
    @Published private(set) var errorMessage: String?
    @Published private(set) var isBuffering = false

    let player = AVPlayer()

    private var statusObservation: NSKeyValueObservation?
    private var timeControlObservation: NSKeyValueObservation?

    init() {
        configureAudioSession()
        configureRemoteCommands()
        observePlayer()
    }

    deinit {
        statusObservation?.invalidate()
        timeControlObservation?.invalidate()
    }

    func play(_ channel: Channel) {
        guard let url = URL(string: channel.url) else {
            errorMessage = "Geçersiz yayın adresi"
            return
        }

        errorMessage = nil
        isBuffering = true
        currentChannel = channel

        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 6
        player.replaceCurrentItem(with: item)
        player.play()
        updateNowPlaying(channel: channel, url: url)
    }

    func stop() {
        player.pause()
        player.replaceCurrentItem(with: nil)
        isPlaying = false
        isBuffering = false
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    func togglePlayPause() {
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
    }

    // MARK: - Audio session

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .moviePlayback, policy: .longFormVideo)
            try session.setActive(true)
        } catch {
            errorMessage = "Ses oturumu hatası"
        }
    }

    // MARK: - Uzaktan kumanda

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.player.play() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.player.pause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.togglePlayPause() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { _ in .commandFailed }
        center.nextTrackCommand.addTarget { _ in .commandFailed }
        center.previousTrackCommand.addTarget { _ in .commandFailed }
    }

    private func observePlayer() {
        statusObservation = player.observe(\.status, options: [.new]) { [weak self] player, _ in
            Task { @MainActor in
                guard let self else { return }
                if player.status == .failed {
                    self.errorMessage = "Yayın açılamadı"
                    self.isPlaying = false
                    self.isBuffering = false
                }
            }
        }

        timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
            Task { @MainActor in
                guard let self else { return }
                self.isPlaying = player.timeControlStatus == .playing
                self.isBuffering = player.timeControlStatus == .waitingToPlayAtSpecifiedRate
            }
        }
    }

    private func updateNowPlaying(channel: Channel, url: URL) {
        var info: [String: Any] = [:]
        info[MPMediaItemPropertyTitle] = channel.name
        info[MPMediaItemPropertyAlbumTitle] = channel.group
        info[MPMediaItemPropertyPlaybackDuration] = 0.0
        info[MPNowPlayingInfoPropertyIsLiveStream] = true
        info[MPNowPlayingInfoPropertyMediaType] = MPNowPlayingInfoMediaType.video.rawValue
        info[MPNowPlayingInfoPropertyAssetURL] = url
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
