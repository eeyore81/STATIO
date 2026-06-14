//
//  AudioManager.swift
//  STATIO
//
import AVFoundation
import SwiftUI
import Combine

// MARK: - 모드별 BGM 매니저

@MainActor
final class AudioManager: ObservableObject {
    static let shared = AudioManager()
    
    @Published var isPlaying = false
    private var player: AVAudioPlayer?
    private var currentMode: CognitiveMode?
    
    // 모드별 트랙 풀 (랜덤 선택)
    private let trackPool: [CognitiveMode: [String]] = [
        .clear:   ["clear_paper", "clear_marimba", "clear_morning"],
        .focus:   ["focus_drone", "focus_pulse", "focus_heartbeat"],
        .rest:    ["rest_lullaby", "rest_breeze", "rest_spa"],
        .observe: ["observe_cosmos", "observe_singingbowl", "observe_nebula"],
    ]
    
    private init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers]
            )
        } catch {
            print("[AudioManager] 세션 실패: \(error)")
        }
    }
    
    // MARK: - Play
    
    func play(for mode: CognitiveMode) {
        // 같은 모드면 유지, 다르면 전환
        guard mode != currentMode else { return }
        currentMode = mode
        
        guard let tracks = trackPool[mode],
              let trackName = tracks.randomElement() else { return }
        
        guard let url = Bundle.main.url(forResource: trackName, withExtension: "wav") else {
            print("[AudioManager] 파일 없음: \(trackName).wav")
            return
        }
        
        // 이전 플레이어 정리
        stop()
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1  // 무한 반복
            player?.volume = 0
            player?.prepareToPlay()
            player?.play()
            
            // 부드러운 fade-in (0.8초)
            fadeIn(duration: 0.8)
            isPlaying = true
        } catch {
            print("[AudioManager] 재생 실패: \(error)")
        }
    }
    
    // MARK: - Stop
    
    func stop() {
        guard player != nil else { return }
        fadeOut(duration: 0.4) { [weak self] in
            self?.player?.stop()
            self?.player = nil
            self?.isPlaying = false
        }
    }
    
    func stopImmediately() {
        player?.stop()
        player = nil
        isPlaying = false
        currentMode = nil
    }
    
    // MARK: - Fade
    
    private func fadeIn(duration: TimeInterval) {
        guard let player else { return }
        player.volume = 0
        let steps = 20
        let stepTime = duration / TimeInterval(steps)
        let targetVolume: Float = 0.35
        
        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepTime * Double(i)) {
                player.volume = targetVolume * Float(i) / Float(steps)
            }
        }
    }
    
    private func fadeOut(duration: TimeInterval, completion: @escaping () -> Void) {
        guard let player else { completion(); return }
        let steps = 10
        let stepTime = duration / TimeInterval(steps)
        let startVolume = player.volume
        
        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepTime * Double(i)) {
                player.volume = startVolume * (1.0 - Float(i) / Float(steps))
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.05, execute: completion)
    }
}
