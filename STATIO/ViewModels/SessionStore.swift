//
//  SessionStore.swift
//  STATIO
//
import Foundation
import Combine

// MARK: - 세션 저장소 (로컬 JSON 영속화)

@MainActor
class SessionStore: ObservableObject {
    @Published var blocks: [Session] = [] {
        didSet { save() }
    }
    @Published var currentBlock: Session? = nil
    
    private let storageURL: URL
    
    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        storageURL = docs.appendingPathComponent("statio_blocks.json")
        load()
    }
    
    // MARK: 영속화
    
    private func load() {
        guard let data = try? Data(contentsOf: storageURL),
              var decoded = try? JSONDecoder().decode([Session].self, from: data) else { return }
        // 앱 강제종료 등으로 남은 stale active → 중단 처리
        for i in decoded.indices where decoded[i].status == .active {
            decoded[i].status = .interrupted
            decoded[i].interruptReason = "앱 종료"
            decoded[i].actualElapsed = 0
        }
        blocks = decoded
    }
    
    private func save() {
        guard let data = try? JSONEncoder().encode(blocks) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }
    
    // MARK: 필터
    
    func blocks(for date: Date) -> [Session] {
        let calendar = Calendar.current
        return blocks.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
            .sorted { $0.timestamp < $1.timestamp }
    }
    
    func todayBlocks() -> [Session] {
        blocks(for: Date())
    }
    
    // MARK: 오늘 통계
    
    var todayModeCounts: [CognitiveMode: Int] {
        let today = todayBlocks().filter { $0.status == .completed }
        var counts: [CognitiveMode: Int] = [:]
        for mode in CognitiveMode.allCases { counts[mode] = 0 }
        for block in today { counts[block.mode, default: 0] += 1 }
        return counts
    }
    
    var todayCompletionRate: Double {
        let today = todayBlocks()
        guard !today.isEmpty else { return 0 }
        let completed = today.filter { $0.status == .completed }.count
        return Double(completed) / Double(today.count)
    }
    
    var todayInterruptedCount: Int {
        todayBlocks().filter { $0.isInterrupted }.count
    }
    
    // MARK: 세션 저장
    
    func startBlock(mode: CognitiveMode,
                    focusSubtype: FocusSubtype? = nil,
                    focusTarget: String? = nil,
                    restSubtype: RestSubtype? = nil,
                    energyBefore: EnergyLevel? = nil,
                    observePrompt: String? = nil) -> Session {
        // STRICT BLOCK: 이미 활성 세션이 있으면 새로 만들지 않음
        if let active = currentBlock, active.status == .active {
            print("[STATIO] ⛔ SessionStore: 이미 활성 세션 존재 — \(active.mode.rawValue)")
            return active
        }
        
        var block = Session(mode: mode)
        block.focusSubtype = focusSubtype
        block.focusTarget = focusTarget
        block.restSubtype = restSubtype
        block.energyBefore = energyBefore
        block.observePrompt = observePrompt
        block.nextModeRecommended = mode.recommendedNext
        
        blocks.append(block)
        currentBlock = block
        return block
    }
    
    func completeSession(summary: String,
                       energyAfter: EnergyLevel?,
                       nextMode: CognitiveMode?) {
        guard var block = currentBlock, block.status == .active else { return }
        block.status = .completed
        block.summary = summary.isEmpty ? nil : summary
        block.energyAfter = energyAfter
        if let next = nextMode { block.nextModeRecommended = next }
        
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
        }
        currentBlock = nil
    }
    
    func interruptSession(reason: String, trigger: InterruptTrigger, actualElapsed: TimeInterval) {
        guard var block = currentBlock, block.status == .active else { return }
        block.status = .interrupted
        block.interruptReason = reason
        block.interruptTrigger = trigger
        block.actualElapsed = actualElapsed
        
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
        }
        currentBlock = nil
    }
    
    // MARK: Clear 모드 액션
    
    func addThought(_ content: String) {
        guard var block = currentBlock, block.mode == .clear, block.status == .active else { return }
        let thought = Thought(content: content)
        block.thoughts.append(thought)
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
            currentBlock = block
        }
    }
    
    func toggleThought(_ thoughtId: UUID) {
        guard var block = currentBlock else { return }
        guard let thoughtIndex = block.thoughts.firstIndex(where: { $0.id == thoughtId }) else { return }
        block.thoughts[thoughtIndex].isProcessed.toggle()
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
            currentBlock = block
        }
    }
    
    func toggleAnyThought(_ thoughtId: UUID) {
        for i in blocks.indices {
            if let ti = blocks[i].thoughts.firstIndex(where: { $0.id == thoughtId }) {
                var updated = blocks
                updated[i].thoughts[ti].isProcessed.toggle()
                blocks = updated
                return
            }
        }
    }
    
    func deleteThought(_ thoughtId: UUID) {
        guard var block = currentBlock else { return }
        block.thoughts.removeAll { $0.id == thoughtId }
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
            currentBlock = block
        }
    }
    
    // MARK: Focus 모드 액션
    
    func addDistraction(_ note: String) {
        guard var block = currentBlock, block.mode == .focus, block.status == .active else { return }
        let distraction = Distraction(note: note)
        block.distractions.append(distraction)
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
            currentBlock = block
        }
    }
    
    // MARK: Observe 모드 액션
    
    func addKeyword(_ keyword: String) {
        guard var block = currentBlock, block.mode == .observe, block.status == .active else { return }
        block.observeKeywords.append(keyword)
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
            currentBlock = block
        }
    }
    
    func addReflectEntry(_ entry: String) {
        guard var block = currentBlock, block.mode == .observe, block.status == .active else { return }
        block.reflectEntries.append(entry)
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
            currentBlock = block
        }
    }
    
    func saveRestNote(_ note: String, emotion: EmotionTag?) {
        guard var block = currentBlock, block.mode == .rest, block.status == .active else { return }
        block.restNote = note.isEmpty ? nil : note
        block.emotionTag = emotion
        if let index = blocks.firstIndex(where: { $0.id == block.id }) {
            blocks[index] = block
            currentBlock = block
        }
    }
}
