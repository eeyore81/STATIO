//
//  EndReviewView.swift
//  STATIO
//
import SwiftUI

// MARK: - 세션 종료 리뷰 (한 줄 요약 필수)

struct EndReviewView: View {
    @ObservedObject var timerVM: TimerViewModel
    @ObservedObject var sessionStore: SessionStore
    var onDismiss: () -> Void
    
    @State private var summary: String = ""
    @State private var selectedEnergy: EnergyLevel = .neutral
    @State private var selectedNextMode: CognitiveMode? = nil
    
    private var completedMode: CognitiveMode? {
        sessionStore.blocks.last { $0.status == .active }?.mode
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 24) {
                    // 헤더
                    if let mode = completedMode {
                        Image(systemName: mode.icon)
                            .font(.system(size: 40))
                        Text("\(mode.rawValue) 완료!")
                            .font(.title3)
                            .fontWeight(.bold)
                    }
                    
                    // 한 줄 요약
                    VStack(alignment: .leading, spacing: 8) {
                        Text("한 줄로 정리해주세요")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        TextField("이 30분의 핵심은...", text: $summary, axis: .vertical)
                            .lineLimit(2...3)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.secondary.opacity(0.06))
                            )
                    }
                    
                    // 에너지 레벨
                    VStack(alignment: .leading, spacing: 8) {
                        Text("지금 에너지는?")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        HStack(spacing: 12) {
                            ForEach(EnergyLevel.allCases, id: \.self) { level in
                                Button {
                                    selectedEnergy = level
                                } label: {
                                    VStack(spacing: 4) {
                                        Image(systemName: energyIcon(level))
                                            .font(.title3)
                                        Text("\(level.rawValue)")
                                            .font(.caption2)
                                            .foregroundStyle(selectedEnergy == level ? .primary : .secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(selectedEnergy == level ?
                                                  energyColor(level).opacity(0.1) :
                                                  Color.clear)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    // 추천 다음 모드
                    if let mode = completedMode {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("다음 모드 추천")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            HStack(spacing: 8) {
                                let recommended = mode.recommendedNext
                                Button {
                                    selectedNextMode = recommended
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: recommended.icon)
                                        Text(recommended.rawValue)
                                            .font(.callout)
                                            .fontWeight(.medium)
                                        Text("추천")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(ModeSkin(mode: recommended).accentColor.opacity(0.15))
                                    )
                                }
                                .buttonStyle(.plain)
                                
                                ForEach(CognitiveMode.allCases.filter { $0 != recommended && $0 != mode }, id: \.self) { alt in
                                    Button {
                                        selectedNextMode = alt
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: alt.icon)
                                            Text(alt.rawValue)
                                        }
                                            .font(.callout)
                                            .foregroundStyle(.secondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 10)
                                            .background(
                                                RoundedRectangle(cornerRadius: 20)
                                                    .stroke(Color.secondary.opacity(0.2))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    
                    // 완료 버튼
                    Button {
                        timerVM.finalizeBlock(
                            summary: summary,
                            energyAfter: selectedEnergy,
                            nextMode: selectedNextMode
                        )
                        onDismiss()
                    } label: {
                        Text("기록하고 완료하기")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(summary.isEmpty ? Color.secondary.opacity(0.3) : Color(hex: "6366F1"))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .disabled(summary.isEmpty)
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(Color(.systemBackground))
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
        }
    }
    
    private func energyIcon(_ level: EnergyLevel) -> String {
        switch level {
        case .exhausted: return "battery.0percent"
        case .tired:     return "battery.25percent"
        case .neutral:   return "battery.50percent"
        case .good:      return "battery.75percent"
        case .great:     return "battery.100percent"
        }
    }
    
    private func energyColor(_ level: EnergyLevel) -> Color {
        switch level {
        case .exhausted: return .red
        case .tired:     return .orange
        case .neutral:   return .yellow
        case .good:      return .green
        case .great:     return .purple
        }
    }
}
