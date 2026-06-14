//
//  TimelineView.swift
//  STATIO
//
import SwiftUI

struct TimelineView: View {
    @ObservedObject var sessionStore: SessionStore
    @State private var selectedDate: Date = Date()
    @State private var selectedBlock: Session? = nil
    @State private var showSessionDetail = false
    
    private let calendar = Calendar.current
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 월 네비게이션
                monthNavigator
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                
                // 요일 헤더
                weekdayHeader
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                
                // 캘린더 그리드
                calendarGrid
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                
                Divider()
                    .padding(.vertical, 16)
                
                // 선택된 날짜의 타임라인
                selectedDateTimeline
            }
            .background(Color(.systemGroupedBackground))
        }
        .sheet(isPresented: $showSessionDetail) {
            if let block = selectedBlock {
                SessionDetailView(block: block)
            }
        }
    }
    
    // MARK: 월 네비게이션
    private var monthNavigator: some View {
        HStack {
            Button {
                selectedDate = calendar.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
            } label: {
                Image(systemName: "chevron.left")
                    .font(.callout)
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(monthYearString(from: selectedDate))
                    .font(.headline)
                Text("\(calendar.component(.year, from: selectedDate))년")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                selectedDate = calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
            } label: {
                Image(systemName: "chevron.right")
                    .font(.callout)
            }
        }
    }
    
    // MARK: 요일 헤더
    private var weekdayHeader: some View {
        HStack {
            ForEach(["일", "월", "화", "수", "목", "금", "토"], id: \.self) { day in
                Text(day)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    // MARK: 캘린더 그리드
    private var calendarGrid: some View {
        let days = daysInMonth(for: selectedDate)
        let columns = Array(repeating: GridItem(.flexible()), count: 7)
        
        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    dayCell(date)
                } else {
                    Color.clear
                        .frame(height: 44)
                }
            }
        }
    }
    
    private func dayCell(_ date: Date) -> some View {
        let dayBlocks = sessionStore.blocks(for: date)
        let isToday = calendar.isDateInToday(date)
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        
        return Button {
            selectedDate = date
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.caption)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundStyle(isSelected ? .white : (isToday ? Color(hex: "6366F1") : .primary))
                
                // 모드 비율 미니 바
                if !dayBlocks.isEmpty {
                    HStack(spacing: 1) {
                        ForEach(CognitiveMode.allCases) { mode in
                            let count = dayBlocks.filter { $0.mode == mode && $0.status == .completed }.count
                            if count > 0 {
                                Circle()
                                    .fill(ModeSkin(mode: mode).accentColor)
                                    .frame(width: 4, height: 4)
                            }
                        }
                    }
                } else {
                    Spacer().frame(height: 4)
                }
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .background(
                isSelected ?
                RoundedRectangle(cornerRadius: 10).fill(Color(hex: "6366F1")) :
                RoundedRectangle(cornerRadius: 10).fill(.clear)
            )
        }
    }
    
    // MARK: 선택된 날짜의 타임라인
    private var selectedDateTimeline: some View {
        let blocks = sessionStore.blocks(for: selectedDate)
        
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(dateString(from: selectedDate))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    if calendar.isDateInToday(selectedDate) {
                        Text("(오늘)")
                            .font(.caption)
                            .foregroundStyle(Color(hex: "6366F1"))
                    }
                    
                    Spacer()
                    
                    if !blocks.isEmpty {
                        let completed = blocks.filter { $0.status == .completed }.count
                        Text("\(completed)/\(blocks.count) 완료")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
                
                if blocks.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "calendar.badge.clock").font(.title).foregroundStyle(.secondary)
                            .font(.title)
                        Text("이 날은 기록이 없어요")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 48)
                } else {
                    VStack(spacing: 4) {
                        ForEach(blocks) { block in
                            timelineBlockRow(block)
                                .onTapGesture {
                                    selectedBlock = block
                                    showSessionDetail = true
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
    
    private func timelineBlockRow(_ block: Session) -> some View {
        HStack(spacing: 12) {
            // 시간
            Text(timeString(from: block.timestamp))
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .leading)
            
            // 세션 바
            RoundedRectangle(cornerRadius: 6)
                .fill(ModeSkin(mode: block.mode).accentColor.opacity(block.isInterrupted ? 0.3 : 0.9))
                .frame(height: 36)
                .overlay {
                    if block.isInterrupted {
                        RoundedRectangle(cornerRadius: 6)
                            .strokeBorder(
                                style: StrokeStyle(lineWidth: 1.5, dash: [4, 4])
                            )
                            .foregroundStyle(.orange)
                    }
                }
                .overlay(alignment: .leading) {
                    HStack(spacing: 6) {
                        Image(systemName: block.mode.icon)
                            .font(.caption)
                        Text(block.mode.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(block.mode == .focus ? .white : .primary)
                        
                        if block.isInterrupted {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding(.leading, 10)
                }
        }
    }
    
    // MARK: Helpers
    
    private func daysInMonth(for date: Date) -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: date),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) else {
            return []
        }
        
        let weekday = calendar.component(.weekday, from: firstDay) - 1
        let days = range.count
        var result: [Date?] = Array(repeating: nil, count: weekday)
        
        for day in 1...days {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                result.append(date)
            }
        }
        
        // 채움
        while result.count % 7 != 0 { result.append(nil) }
        return result
    }
    
    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M월"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }
    
    private func dateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M월 d일 EEEE"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: 세션 상세

struct SessionDetailView: View {
    let block: Session
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 헤더
                    HStack {
                        Image(systemName: block.mode.icon)
                            .font(.largeTitle)
                        VStack(alignment: .leading) {
                            Text(block.mode.rawValue)
                                .font(.title2)
                                .fontWeight(.bold)
                            Text(block.isInterrupted ? "중단됨" : "완료")
                                .font(.caption)
                                .foregroundStyle(block.isInterrupted ? .orange : .green)
                        }
                        Spacer()
                    }
                    
                    // 시간
                    HStack {
                        Image(systemName: "clock")
                            .foregroundStyle(.secondary)
                        Text(timeFormatter.string(from: block.timestamp))
                            .font(.callout)
                        Text("· \(Int(block.contractedDuration / 60))분 세션")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                        if block.isInterrupted, let elapsed = block.actualElapsed {
                            Text("(실제 \(Int(elapsed / 60))분)")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                    
                    // 요약
                    if let summary = block.summary {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("한 줄 요약")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(summary)
                                .font(.callout)
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(ModeSkin(mode: block.mode).accentColor.opacity(0.08))
                                )
                        }
                    }
                    
                    // 생각 (Clear)
                    if !block.thoughts.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("쏟아낸 생각 (\(block.thoughts.count)개)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            ForEach(block.thoughts) { thought in
                                HStack(spacing: 8) {
                                    Image(systemName: thought.isProcessed ? "checkmark.circle.fill" : "circle")
                                        .font(.caption)
                                        .foregroundStyle(thought.isProcessed ? .green : .secondary)
                                    Text(thought.content)
                                        .font(.callout)
                                        .strikethrough(thought.isProcessed)
                                }
                            }
                        }
                    }
                    
                    // 방해 (Focus)
                    if !block.distractions.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("방해 기록 (\(block.distractions.count)회)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            ForEach(block.distractions) { d in
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.caption)
                                        .foregroundStyle(.orange)
                                    Text(d.note)
                                        .font(.callout)
                                }
                            }
                        }
                    }
                    
                    // 성찰 기록
                    if !block.reflectEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("성찰 기록").font(.caption).foregroundStyle(.secondary)
                            ForEach(Array(block.reflectEntries.enumerated()), id: \.offset) { _, entry in
                                HStack(spacing: 6) {
                                    Image(systemName: "sparkle").font(.caption2).foregroundStyle(Color(hex: "C4B5FD"))
                                    Text(entry).font(.callout)
                                }
                            }
                        }
                    }
                    
                    // 충전 노트
                    if let note = block.restNote {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("충전 노트").font(.caption).foregroundStyle(.secondary)
                            HStack(spacing: 6) {
                                Text(note).font(.callout)
                                if let emoji = block.emotionTag { Text(emoji.rawValue).font(.caption) }
                            }
                            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: "FF9A76").opacity(0.06)))
                        }
                    }
                    
                    // 키워드 (Observe)
                    if !block.observeKeywords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("관찰 키워드")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 6) {
                                ForEach(block.observeKeywords, id: \.self) { word in
                                    Text(word)
                                        .font(.callout)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Capsule().fill(Color(hex: "6366F1").opacity(0.1)))
                                }
                            }
                        }
                    }
                    
                    // 중단 사유
                    if let reason = block.interruptReason {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("중단 사유")
                                .font(.caption)
                                .foregroundStyle(.orange)
                            Text(reason)
                                .font(.callout)
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.orange.opacity(0.06))
                                )
                        }
                    }
                }
                .padding(24)
            }
            .navigationTitle("세션 상세")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var timeFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "a h:mm"
        f.locale = Locale(identifier: "ko_KR")
        return f
    }
}
