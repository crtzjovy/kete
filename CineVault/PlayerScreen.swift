import SwiftUI
import AVKit
import AVFoundation

/// Plays one video that the PC streams, remembers the position every 10 seconds and resumes next time.
@MainActor
final class PlayerModel: ObservableObject {
    @Published var player: AVPlayer?
    @Published var error: String?

    private var timeObserver: Any?
    private var statusObserver: NSKeyValueObservation?
    private var movieId = 0
    private var onSave: ((Int, Int) -> Void)?

    func start(url: URL, movieId: Int, resumeAt: Double, onSave: @escaping (Int, Int) -> Void) {
        self.movieId = movieId
        self.onSave = onSave
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // the video still plays (only the silent switch may mute it)
        }
        let item = AVPlayerItem(url: url)
        let p = AVPlayer(playerItem: item)
        statusObserver = item.observe(\.status, options: [.new]) { [weak self] observed, _ in
            let failed = observed.status == .failed
            let text = observed.error?.localizedDescription ?? "unknown error"
            DispatchQueue.main.async {
                if failed {
                    self?.error = "This video cannot be played: " + text
                }
            }
        }
        if resumeAt > 5 {
            p.seek(to: CMTime(seconds: resumeAt, preferredTimescale: 600))
        }
        timeObserver = p.addPeriodicTimeObserver(forInterval: CMTime(seconds: 10, preferredTimescale: 1), queue: .main) { [weak self] time in
            let s = time.seconds
            if s.isFinite && s > 0 {
                self?.onSave?(self?.movieId ?? 0, Int(s))
            }
        }
        player = p
        p.play()
    }

    func stop() {
        guard let p = player else { return }
        var seconds = p.currentTime().seconds
        if !seconds.isFinite { seconds = 0 }
        var total = 0.0
        if let d = p.currentItem?.duration.seconds, d.isFinite { total = d }
        if total > 0 && seconds > total - 60 { seconds = 0 }      // finished: start from the beginning next time
        onSave?(movieId, Int(seconds))
        if let t = timeObserver {
            p.removeTimeObserver(t)
        }
        timeObserver = nil
        statusObserver = nil
        p.pause()
        player = nil
    }
}

struct PlayerScreen: View {
    let movie: Movie
    @EnvironmentObject var session: Session
    @EnvironmentObject var library: Library
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model = PlayerModel()

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black.ignoresSafeArea()
            if let p = model.player {
                VideoPlayer(player: p)
                    .ignoresSafeArea()
            }
            if let e = model.error {
                VStack(spacing: 14) {
                    Text(e)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                    Button("Close") { dismiss() }
                        .buttonStyle(PrimaryButtonStyle())
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.black.opacity(0.55))
                    .clipShape(Circle())
            }
            .padding(14)
        }
        .onAppear {
            guard let url = session.streamURL(id: movie.id) else {
                model.error = "The video address is not valid."
                return
            }
            let resume = Double(library.progress[movie.id] ?? 0)
            session.postQuiet("/api/view", ["id": movie.id])
            model.start(url: url, movieId: movie.id, resumeAt: resume) { id, seconds in
                library.saveProgress(movieId: id, seconds: seconds, session: session)
            }
        }
        .onDisappear {
            model.stop()
            library.refreshShelves()
        }
    }
}
