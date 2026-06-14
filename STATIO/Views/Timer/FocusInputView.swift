//
//  FocusInputView.swift
//  STATIO
//
import SwiftUI

// MARK: - Focus 모드 입력: 서브타입별 완전히 다른 UI

struct FocusInputView: View {
    @ObservedObject var sessionStore: SessionStore
    @State private var showDistractionSheet = false
    @State private var distractionNote = ""
    @State private var absorptionNote = ""
    @State private var repCount: Int = 0
    
    private var subtype: FocusSubtype {
        sessionStore.currentBlock?.focusSubtype ?? .production
    }
    
    private var target: String {
        sessionStore.currentBlock?.focusTarget ?? ""
    }
    
    var body: some View {
        VStack(spacing: 16) {
            targetBadge
            switch subtype {
            case .production: productionUI
            case .absorption: absorptionUI
            case .training:   trainingUI
            }
        }
        .sheet(isPresented: $showDistractionSheet) { distractionSheet }
    }
    
    private var targetBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: subtype.icon)
            Text(target)
                .font(.callout)
                .foregroundStyle(Color(hex: "00D4AA").opacity(0.8))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(hex: "00D4AA").opacity(0.1)))
    }
    
    // ── 생산: 방해 로깅 ──
    private var productionUI: some View {
        let distractions = sessionStore.currentBlock?.distractions ?? []
        return VStack(spacing: 12) {
            Button { showDistractionSheet = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.bubble")
                    Text("방해가 있다면 탭").font(.callout)
                }
                .foregroundStyle(Color(hex: "00D4AA").opacity(0.6))
                .padding(.vertical, 12).frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "00D4AA").opacity(0.06)))
            }
            if !distractions.isEmpty {
                Label("방해 \(distractions.count)회", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption).foregroundStyle(.orange)
            } else {
                Label("딥 포커스 진행 중", systemImage: "checkmark.shield.fill")
                    .font(.caption).foregroundStyle(Color(hex: "00D4AA"))
            }
        }
    }
    
    // ── 흡수: 한 줄 인사이트 메모 ──
    private var absorptionUI: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.pages").font(.title).foregroundStyle(Color(hex: "00D4AA"))
            Text("핵심 인사이트를 메모하세요").font(.caption).foregroundStyle(Color(hex: "00D4AA").opacity(0.5))
            
            TextField("이 순간 깨달은 것...", text: $absorptionNote)
                .font(.callout).foregroundStyle(.white)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemBackground).opacity(0.08)))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "00D4AA").opacity(0.2), lineWidth: 1))
            
            Button {
                let note = absorptionNote.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !note.isEmpty else { return }
                sessionStore.addDistraction(note)
                absorptionNote = ""
                HapticManager.shared.thoughtAdded()
            } label: {
                Label("메모 저장", systemImage: "plus.circle")
                    .font(.caption).foregroundStyle(Color(hex: "00D4AA").opacity(0.6))
            }
        }
    }
    
    // ── 훈련: 반복 카운터 ──
    private var trainingUI: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.triangle.2.circlepath").font(.title).foregroundStyle(Color(hex: "00D4AA"))
            Text("반복 횟수").font(.caption).foregroundStyle(Color(hex: "00D4AA").opacity(0.5))
            
            Text("\(repCount)")
                .font(.system(size: 48, weight: .bold, design: .monospaced))
                .foregroundStyle(Color(hex: "00D4AA")).contentTransition(.numericText())
            
            HStack(spacing: 24) {
                Button { if repCount > 0 { repCount -= 1 } } label: {
                    Image(systemName: "minus.circle.fill").font(.title).foregroundStyle(Color(hex: "00D4AA").opacity(0.4))
                }
                Button { repCount += 1; HapticManager.shared.thoughtAdded() } label: {
                    Image(systemName: "plus.circle.fill").font(.system(size: 44)).foregroundStyle(Color(hex: "00D4AA"))
                }
            }
            Text("탭할 때마다 1회 추가").font(.caption2).foregroundStyle(Color(hex: "00D4AA").opacity(0.3))
        }
    }
    
    private var distractionSheet: some View {
        VStack(spacing: 24) {
            Text("방해 기록").font(.headline).padding(.top, 32)
            TextField("무엇이 방해했나요?", text: $distractionNote)
                .padding(16).background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.08)))
                .padding(.horizontal, 24)
            Button {
                sessionStore.addDistraction(distractionNote.isEmpty ? "방해" : distractionNote)
                distractionNote = ""; showDistractionSheet = false
                HapticManager.shared.distractionLogged()
            } label: {
                Text("기록하고 돌아가기").fontWeight(.semibold)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(Color(hex: "00D4AA")).foregroundStyle(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }.padding(.horizontal, 24)
            Spacer()
        }.presentationDetents([.height(260)])
    }
}
