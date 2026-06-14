//
//  TimerViewModel.swift
//  STATIO
//
import Foundation
import SwiftUI
import Combine

// MARK: - 타이머 상태 관리

@MainActor
class TimerViewModel: ObservableObject {
    @Published var remainingSeconds: Int = 1800  // 30분 = 1800초
    @Published var isRunning: Bool = false
    @Published var currentMode: CognitiveMode?
    @Published var totalSeconds: Int = 1800
    
    private var timer: AnyCancellable?
    private let sessionStore: SessionStore
    private var startedAt: Date?
    private var pausedAt: Date?
    private var totalPausedDuration: TimeInterval = 0  // ← 백그라운드 대응
    
    init(sessionStore: SessionStore) {
        self.sessionStore = sessionStore
    }
    
    // MARK: Computed
    
    var progress: Double {
        Double(totalSeconds - remainingSeconds) / Double(totalSeconds)
    }
    
    var remainingFormatted: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var isActive: Bool {
        isRunning || (currentMode != nil && !isRunning && remainingSeconds < totalSeconds)
    }
    
    // MARK: 타이머 제어
    
    func start(mode: CognitiveMode,
               focusSubtype: FocusSubtype? = nil,
               focusTarget: String? = nil,
               restSubtype: RestSubtype? = nil,
               energyBefore: EnergyLevel? = nil,
               observePrompt: String? = nil) {
        // STRICT BLOCK: 이미 진행 중이면 새 세션 시작 불가
        guard !isRunning, currentMode == nil else {
            print("[STATIO] ⛔ 세션 중복 시작 차단됨 — 현재 \(currentMode?.rawValue ?? "?" ) 진행 중")
            return
        }
        
        currentMode = mode
        totalSeconds = Int(mode.defaultDuration)
        remainingSeconds = totalSeconds
        startedAt = Date()
        pausedAt = nil
        totalPausedDuration = 0
        
        // 세션 생성
        _ = sessionStore.startBlock(
            mode: mode,
            focusSubtype: focusSubtype,
            focusTarget: focusTarget,
            restSubtype: restSubtype,
            energyBefore: energyBefore,
            observePrompt: observePrompt
        )
        
        // 타이머 시작
        isRunning = true
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
        
        // BGM 시작
        AudioManager.shared.play(for: mode)
        
        // 라이브 액티비티 시작
        LiveActivityManager.shared.start(mode: mode, totalSeconds: totalSeconds)
        
        // 위젯 동기화
        syncWidgetData()
    }
    
    private func tick() {
        guard isRunning, let start = startedAt else { return }
        let elapsed = Int(Date().timeIntervalSince(start) - totalPausedDuration)
        remainingSeconds = max(totalSeconds - elapsed, 0)
        
        // 위젯 + 라이브 액티비티 5초마다 갱신
        if remainingSeconds % 5 == 0, let mode = currentMode {
            syncWidgetData()
            LiveActivityManager.shared.update(mode: mode, remainingSeconds: remainingSeconds, totalSeconds: totalSeconds)
        }
        
        // 5분 전 알림
        if remainingSeconds == 300 {
            HapticManager.shared.blockEndingSoon()
        }
        
        // 종료
        if remainingSeconds == 0 {
            HapticManager.shared.blockEnded()
            isRunning = false
        }
    }
    
    // MARK: 긴급 중단
    
    func emergencyInterrupt(reason: String, trigger: InterruptTrigger) {
        let elapsed = startedAt.map { Date().timeIntervalSince($0) } ?? 0
        isRunning = false
        timer?.cancel()
        startedAt = nil
        sessionStore.interruptSession(reason: reason, trigger: trigger, actualElapsed: elapsed)
        HapticManager.shared.emergencyInterrupt()
        AudioManager.shared.stopImmediately()
        LiveActivityManager.shared.end()
        clearWidgetData()
        currentMode = nil
    }
    
    // MARK: 세션 완료 (타이머 자연 종료)
    
    func completeSession() {
        isRunning = false
        timer?.cancel()
        startedAt = nil
    }
    
    func finalizeBlock(summary: String, energyAfter: EnergyLevel?, nextMode: CognitiveMode?) {
        sessionStore.completeSession(summary: summary, energyAfter: energyAfter, nextMode: nextMode)
        AudioManager.shared.stop()
        LiveActivityManager.shared.end()
        clearWidgetData()
        startedAt = nil
        currentMode = nil
    }
    
    // MARK: 정리
    
    func stop() {
        isRunning = false
        timer?.cancel()
        startedAt = nil
        pausedAt = nil
        totalPausedDuration = 0
        AudioManager.shared.stopImmediately()
        LiveActivityManager.shared.end()
        clearWidgetData()
    }
    
    func pause() {
        guard isRunning else { return }
        isRunning = false
        timer?.cancel()
        pausedAt = Date()
        AudioManager.shared.stopImmediately()
    }
    
    func resume() {
        guard !isRunning, let paused = pausedAt else { return }
        totalPausedDuration += Date().timeIntervalSince(paused)
        isRunning = true
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { [weak self] _ in self?.tick() }
        if let mode = currentMode { AudioManager.shared.play(for: mode) }
    }
    
    // MARK: 위젯 데이터
    
    private func syncWidgetData() {
        let defaults = UserDefaults(suiteName: "group.com.statio")
        if let mode = currentMode {
            defaults?.set(mode.rawValue, forKey: "widget_activeMode")
            defaults?.set(mode.icon, forKey: "widget_modeIcon")
            defaults?.set(remainingSeconds, forKey: "widget_remaining")
        }
        let today = sessionStore.todayBlocks()
        defaults?.set(today.filter { $0.status == .completed }.count, forKey: "widget_completed")
        defaults?.set(today.count, forKey: "widget_total")
    }
    
    private func clearWidgetData() {
        let defaults = UserDefaults(suiteName: "group.com.statio")
        defaults?.removeObject(forKey: "widget_activeMode")
        defaults?.removeObject(forKey: "widget_modeIcon")
        defaults?.removeObject(forKey: "widget_remaining")
    }
}

// MARK: - 햅틱 매니저

struct HapticManager {
    static let shared = HapticManager()
    
    func blockStarted() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    func blockEndingSoon() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred()
    }
    
    func blockEnded() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        // 이중 탭 느낌
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            let second = UIImpactFeedbackGenerator(style: .medium)
            second.impactOccurred()
        }
    }
    
    func emergencyInterrupt() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let second = UINotificationFeedbackGenerator()
            second.notificationOccurred(.error)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let third = UINotificationFeedbackGenerator()
            third.notificationOccurred(.error)
        }
    }
    
    func thoughtAdded() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    func distractionLogged() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}
