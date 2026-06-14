//
//  TodayDashboardView.swift
//  STATIO
//
import SwiftUI

struct TodayDashboardView: View {
    @ObservedObject var sessionStore: SessionStore
    @ObservedObject var timerVM: TimerViewModel
    var onStartMode: (CognitiveMode) -> Void
    var onCancelBlock: () -> Void
    @State private var thoughtsExpanded = true
    
    private var todayBlocks: [Session] { sessionStore.todayBlocks() }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    dateHeader
                    todaySummary
                    quickStartSection
                    todayTimelineMini
                    clearThoughtsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .background(Color(.systemGroupedBackground))
        }
    }
    
    // MARK: 날짜 헤더
    private var dateHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(formattedDate)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(weekdayString)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.top, 8)
    }
    
    // MARK: 오늘 요약 (완료수 + 모드별 카운트)
    private var todaySummary: some View {
        let completed = todayBlocks.filter { $0.status == .completed }.count
        return VStack(spacing: 12) {
            HStack {
                Text("\(completed) 세션 완료")
                    .font(.title3)
                    .fontWeight(.bold)
                Spacer()
            }
            
            // 모드별 바
            HStack(spacing: 4) {
                ForEach(CognitiveMode.allCases) { mode in
                    let count = sessionStore.todayModeCounts[mode] ?? 0
                    if count > 0 {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(ModeSkin(mode: mode).accentColor)
                            .frame(width: max(CGFloat(count) * 32, 32), height: 10)
                    }
                }
                Spacer()
            }
            
            // 모드 아이콘 + 숫자
            HStack(spacing: 18) {
                ForEach(CognitiveMode.allCases) { mode in
                    let count = sessionStore.todayModeCounts[mode] ?? 0
                    HStack(spacing: 4) {
                        Image(systemName: mode.icon)
                            .font(.callout)
                            .fontWeight(.semibold)
                            .foregroundStyle(ModeSkin(mode: mode).accentColor)
                        Text("\(count)")
                            .font(.callout)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.primary)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.03), radius: 8, y: 2)
        )
    }
    private var clearThoughtsSection: some View {
        let allThoughts = sessionStore.blocks
            .filter { $0.mode == .clear }
            .flatMap { $0.thoughts }
            .filter { !$0.isProcessed }
        
        let allReflections = todayBlocks
            .filter { $0.mode == .observe }
            .flatMap { $0.reflectEntries }
        
        let allRestNotes = todayBlocks
            .filter { $0.mode == .rest }
            .compactMap { session -> (note: String, emotion: String?)? in
                guard let note = session.restNote else { return nil }
                return (note, session.emotionTag?.rawValue)
            }
        
        guard !allThoughts.isEmpty || !allReflections.isEmpty || !allRestNotes.isEmpty else { return AnyView(EmptyView()) }
        
        return AnyView(
            VStack(alignment: .leading, spacing: 16) {
                // Clear 생각
                if !allThoughts.isEmpty {
                    Button { withAnimation(.easeInOut(duration: 0.2)) { thoughtsExpanded.toggle() } } label: {
                        HStack {
                            sectionHeader(icon: "text.bubble", color: Color(hex: "FFB800"), title: "쏟아낸 생각", count: allThoughts.count)
                            Spacer()
                            Image(systemName: thoughtsExpanded ? "chevron.down" : "chevron.right")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }.buttonStyle(.plain)
                    
                    if thoughtsExpanded {
                    VStack(spacing: 4) {
                        ForEach(allThoughts) { thought in
                            Button {
                                sessionStore.toggleAnyThought(thought.id)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: thought.isProcessed ? "checkmark.circle.fill" : "circle")
                                        .font(.caption).foregroundStyle(thought.isProcessed ? Color(hex: "FFB800") : .secondary.opacity(0.3))
                                    Text(thought.content).font(.callout)
                                        .strikethrough(thought.isProcessed).foregroundStyle(thought.isProcessed ? .secondary : .primary)
                                    Spacer()
                                }
                                .padding(.vertical, 6).padding(.horizontal, 12)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: "FFB800").opacity(0.04)))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    }
                }
                
                // 성찰 기록
                if !allReflections.isEmpty {
                    sectionHeader(icon: "sparkles", color: Color(hex: "C4B5FD"), title: "성찰 기록", count: allReflections.count)
                    VStack(spacing: 4) {
                        ForEach(Array(allReflections.enumerated()), id: \.offset) { _, entry in
                            entryRow(text: entry, color: Color(hex: "C4B5FD"))
                        }
                    }
                }
                
                // 충전 감정노트
                if !allRestNotes.isEmpty {
                    sectionHeader(icon: "leaf", color: Color(hex: "FF9A76"), title: "충전 노트", count: allRestNotes.count)
                    VStack(spacing: 4) {
                        ForEach(Array(allRestNotes.enumerated()), id: \.offset) { _, item in
                            HStack(spacing: 8) {
                                Circle().fill(Color(hex: "FF9A76").opacity(0.3)).frame(width: 6, height: 6)
                                Text(item.note).font(.callout)
                                if let emoji = item.emotion {
                                    Text(emoji).font(.caption)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 6).padding(.horizontal, 12)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: "FF9A76").opacity(0.04)))
                        }
                    }
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(.systemBackground)).shadow(color: .black.opacity(0.03), radius: 6, y: 1))
        )
    }
    
    private func sectionHeader(icon: String, color: Color, title: String, count: Int) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(color)
            Text(title).font(.caption).fontWeight(.semibold).foregroundStyle(.secondary)
            Spacer()
            Text("\(count)개").font(.caption).foregroundStyle(.secondary)
        }
    }
    
    private func entryRow(text: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color.opacity(0.3)).frame(width: 6, height: 6)
            Text(text).font(.callout)
            Spacer()
        }
        .padding(.vertical, 6).padding(.horizontal, 12)
        .background(RoundedRectangle(cornerRadius: 10).fill(color.opacity(0.04)))
    }
    
    // MARK: 빠른 시작 / 진행 중
    @ViewBuilder
    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if timerVM.isRunning, let block = sessionStore.currentBlock {
                activeCancelCard(block)
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(CognitiveMode.allCases) { mode in
                        Button {
                            onStartMode(mode)
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: mode.icon)
                                    .font(.title)
                                Text(mode.rawValue)
                                    .font(.callout)
                                    .fontWeight(.semibold)
                                Text(mode.description)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(ModeSkin(mode: mode).cardBackgroundColor)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(ModeSkin(mode: mode).accentColor.opacity(0.2), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    // MARK: 오늘 타임라인 미니
    private var todayTimelineMini: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("오늘의 흐름")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
            
            if todayBlocks.isEmpty {
                Text("아직 시작된 세션이 없어요\n모드를 선택해 첫 세션을 시작해보세요")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            } else {
                VStack(spacing: 2) {
                    ForEach(todayBlocks) { block in
                        timelineRow(block)
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.03), radius: 6, y: 1)
                )
            }
        }
    }
    
    @ViewBuilder
    private func timelineRow(_ block: Session) -> some View {
        let elapsedMin: Int = block.isInterrupted
            ? Int((block.actualElapsed ?? 0) / 60)
            : Int(block.contractedDuration / 60)
        let isActive = block.status == .active
        let opacity: Double = block.isInterrupted ? 0.35 : (isActive ? 1.0 : 0.7)
        
        return HStack(spacing: 12) {
            Text(timeString(from: block.timestamp))
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .leading)
            
            RoundedRectangle(cornerRadius: 4)
                .fill(ModeSkin(mode: block.mode).accentColor.opacity(opacity))
                .frame(height: 28)
                .overlay(alignment: .leading) {
                    HStack(spacing: 4) {
                        Image(systemName: block.mode.icon)
                            .font(.caption2)
                        Text(block.mode.rawValue)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundStyle(block.mode == .focus ? .white : .primary)
                    }
                    .padding(.leading, 8)
                }
                .overlay {
                    if block.isInterrupted {
                        RoundedRectangle(cornerRadius: 4)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                            .foregroundStyle(.orange.opacity(0.5))
                    }
                    if isActive {
                        RoundedRectangle(cornerRadius: 4)
                            .strokeBorder(Color.primary.opacity(0.3), lineWidth: 1.5)
                    }
                }
            
            Text("\(elapsedMin)분")
                .font(.caption)
                .foregroundStyle(block.isInterrupted ? .orange : .secondary)
                .frame(width: 32, alignment: .trailing)
            
            if block.isInterrupted {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            } else if isActive {
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(ModeSkin(mode: block.mode).accentColor)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.green)
            }
        }
    }
    
    // MARK: 진행 중 취소 카드
    private func activeCancelCard(_ block: Session) -> some View {
        Button {
            onCancelBlock()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: block.mode.icon)
                        Text(block.mode.rawValue)
                            .fontWeight(.semibold)
                    }
                    Text(timerVM.remainingFormatted)
                        .font(.title3)
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .foregroundStyle(ModeSkin(mode: block.mode).accentColor)
                }
                Spacer()
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary.opacity(0.5))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(ModeSkin(mode: block.mode).cardBackgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(ModeSkin(mode: block.mode).accentColor.opacity(0.3), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: Helpers
    private var completedCount: Int {
        todayBlocks.filter { $0.status == .completed }.count
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M월 d일 EEEE"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: Date())
    }
    
    private var weekdayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy년"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: Date())
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
