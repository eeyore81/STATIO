//
//  STATIOLiveActivity.swift
//  STATIO Widget Extension
//
import ActivityKit
import WidgetKit
import SwiftUI

struct STATIOLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: STATIOActivityAttributes.self) { context in
            // Lock Screen
            HStack(spacing: 16) {
                Image(systemName: context.state.modeIcon)
                    .font(.title2)
                    .foregroundStyle(accentColor(for: context.attributes.mode))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(context.attributes.mode)
                        .font(.caption)
                        .fontWeight(.medium)
                    Text(formatTime(context.state.remainingSeconds))
                        .font(.title)
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .foregroundStyle(accentColor(for: context.attributes.mode))
                }
                
                Spacer()
                
                // 프로그레스
                ZStack {
                    Circle().stroke(.secondary.opacity(0.2), lineWidth: 4).frame(width: 44, height: 44)
                    Circle().trim(from: 0, to: context.state.progress)
                        .stroke(accentColor(for: context.attributes.mode), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 44, height: 44).rotationEffect(.degrees(-90))
                }
            }
            .padding()
            .activityBackgroundTint(.black.opacity(0.8))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: context.state.modeIcon).font(.title2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(formatTime(context.state.remainingSeconds))
                        .font(.title).fontWeight(.bold).monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: context.state.progress).tint(accentColor(for: context.attributes.mode))
                }
            } compactLeading: {
                Image(systemName: context.state.modeIcon).font(.caption)
            } compactTrailing: {
                Text(formatTime(context.state.remainingSeconds))
                    .font(.caption2).monospacedDigit().fontWeight(.bold)
            } minimal: {
                Image(systemName: context.state.modeIcon).font(.caption)
            }
        }
    }
    
    private func formatTime(_ s: Int) -> String {
        String(format: "%02d:%02d", s / 60, s % 60)
    }
    
    private func accentColor(for mode: String) -> Color {
        switch mode {
        case "정리": return Color(hex: "FFB800")
        case "몰입": return Color(hex: "00D4AA")
        case "충전": return Color(hex: "FF9A76")
        case "성찰": return Color(hex: "C4B5FD")
        default: return .white
        }
    }
}

// MARK: - Shared Types (Widget Extension needs these)

struct STATIOActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var modeName: String; var modeIcon: String
        var remainingSeconds: Int; var totalSeconds: Int; var progress: Double
    }
    var mode: String
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
