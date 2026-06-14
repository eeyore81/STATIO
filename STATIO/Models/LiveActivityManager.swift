//
//  LiveActivityManager.swift
//  STATIO
//
import ActivityKit
import SwiftUI

// MARK: - 라이브 액티비티 속성

struct STATIOActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var modeName: String
        var modeIcon: String
        var remainingSeconds: Int
        var totalSeconds: Int
        var progress: Double
    }
    
    var mode: String
}

// MARK: - 라이브 액티비티 매니저

@MainActor
final class LiveActivityManager {
    static let shared = LiveActivityManager()
    private var activity: Activity<STATIOActivityAttributes>?
    
    private init() {}
    
    func start(mode: CognitiveMode, totalSeconds: Int) {
        let attributes = STATIOActivityAttributes(mode: mode.rawValue)
        let state = STATIOActivityAttributes.ContentState(
            modeName: mode.rawValue,
            modeIcon: mode.icon,
            remainingSeconds: totalSeconds,
            totalSeconds: totalSeconds,
            progress: 0
        )
        
        do {
            activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
        } catch {
            print("[LiveActivity] 시작 실패: \(error)")
        }
    }
    
    func update(mode: CognitiveMode, remainingSeconds: Int, totalSeconds: Int) {
        let progress = Double(totalSeconds - remainingSeconds) / Double(totalSeconds)
        let state = STATIOActivityAttributes.ContentState(
            modeName: mode.rawValue,
            modeIcon: mode.icon,
            remainingSeconds: remainingSeconds,
            totalSeconds: totalSeconds,
            progress: progress
        )
        Task { await activity?.update(ActivityContent(state: state, staleDate: nil)) }
    }
    
    func end() {
        Task { await activity?.end(dismissalPolicy: .immediate) }
        activity = nil
    }
}
