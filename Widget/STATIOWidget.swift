//
//  STATIOWidget.swift
//  STATIO Widget
//
import WidgetKit
import SwiftUI

// MARK: - 타임라인 엔트리

struct STATIOEntry: TimelineEntry {
    let date: Date
    let activeMode: String?
    let modeIcon: String?
    let remainingSeconds: Int?
    let todayCompleted: Int
    let todayTotal: Int
}

// MARK: - Provider

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> STATIOEntry {
        STATIOEntry(date: Date(), activeMode: nil, modeIcon: nil, remainingSeconds: nil, todayCompleted: 0, todayTotal: 0)
    }
    
    func getSnapshot(in context: Context, completion: @escaping (STATIOEntry) -> Void) {
        let entry = loadEntry()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<STATIOEntry>) -> Void) {
        let entry = loadEntry()
        let nextUpdate = Date().addingTimeInterval(60)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func loadEntry() -> STATIOEntry {
        let defaults = UserDefaults(suiteName: "group.com.statio")
        return STATIOEntry(
            date: Date(),
            activeMode: defaults?.string(forKey: "widget_activeMode"),
            modeIcon: defaults?.string(forKey: "widget_modeIcon"),
            remainingSeconds: defaults?.integer(forKey: "widget_remaining"),
            todayCompleted: defaults?.integer(forKey: "widget_completed") ?? 0,
            todayTotal: defaults?.integer(forKey: "widget_total") ?? 0
        )
    }
}

// MARK: - Widget Views

struct STATIOWidgetEntryView: View {
    var entry: Provider.Entry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("STATIO")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(hex: "6366F1"))
                Spacer()
                Text("\(entry.todayCompleted)/\(entry.todayTotal)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if let icon = entry.modeIcon, let mode = entry.activeMode, let remaining = entry.remainingSeconds {
                VStack(alignment: .leading, spacing: 4) {
                    Text(icon)
                        .font(.title2)
                    Text(mode)
                        .font(.caption)
                        .fontWeight(.medium)
                    Text(formatTime(remaining))
                        .font(.title)
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text("🧹⚡🌿🧘")
                        .font(.title3)
                    Text("모드를 선택해\n시작하세요")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

// MARK: - Widget Configuration

struct STATIOWidget: Widget {
    let kind = "STATIOWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            STATIOWidgetEntryView(entry: entry)
                .containerBackground(Color(hex: "F8F9FA"), for: .widget)
        }
        .configurationDisplayName("STATIO")
        .description("현재 인지 상태와 타이머를 확인하세요")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
