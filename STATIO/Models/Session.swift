//
//  Block.swift
//  STATIO
//
import Foundation

// MARK: - 생각 파편 (Clear 모드)

struct Thought: Identifiable, Codable, Equatable {
    let id: UUID
    var content: String
    var isProcessed: Bool
    let createdAt: Date
    
    init(content: String) {
        self.id = UUID()
        self.content = content
        self.isProcessed = false
        self.createdAt = Date()
    }
}

// MARK: - 방해 기록 (Focus 모드)

struct Distraction: Identifiable, Codable, Equatable {
    let id: UUID
    var note: String
    let timestamp: Date
    
    init(note: String) {
        self.id = UUID()
        self.note = note
        self.timestamp = Date()
    }
}

// MARK: - 30분 인지 세션

struct Session: Identifiable, Codable, Equatable {
    // 기본
    let id: UUID
    let timestamp: Date              // 세션 시작 시각
    let mode: CognitiveMode          // 계약한 모드 (불변)
    var status: SessionStatus          // 진행 상태
    
    // 계약 정보
    var contractedDuration: TimeInterval  // 모드별 상이 (Clear=600, 나머지=1800)
    var actualElapsed: TimeInterval?  // 중단 시 실제 경과 시간
    
    // Focus 서브타입
    var focusSubtype: FocusSubtype?
    var focusTarget: String?
    
    // Rest 서브타입
    var restSubtype: RestSubtype?
    
    // 모드별 데이터
    var thoughts: [Thought] = []
    var distractions: [Distraction] = []
    var observeKeywords: [String] = []
    var observePrompt: String?
    
    // 감정/에너지
    var emotionTag: EmotionTag?
    var energyBefore: EnergyLevel?
    var energyAfter: EnergyLevel?
    var restNote: String?           // 정서충전 감정 노트
    var reflectEntries: [String] = []  // 성찰 기록
    
    // 리뷰
    var summary: String?
    var nextModeRecommended: CognitiveMode?
    
    // 중단 정보
    var interruptReason: String?
    var interruptTrigger: InterruptTrigger?
    
    // MARK: Init
    init(mode: CognitiveMode, timestamp: Date = Date()) {
        self.id = UUID()
        self.timestamp = timestamp
        self.mode = mode
        self.status = .active
        self.contractedDuration = mode.defaultDuration
    }
    
    // MARK: Computed
    var isInterrupted: Bool { status == .interrupted }
    
    var completedThoughts: [Thought] {
        thoughts.filter { $0.isProcessed }
    }
    
    var unprocessedThoughts: [Thought] {
        thoughts.filter { !$0.isProcessed }
    }
    
    var distractionCount: Int { distractions.count }
    
    var isDeepFocus: Bool {
        mode == .focus && status == .completed && distractions.isEmpty
    }
}
