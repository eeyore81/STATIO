//
//  FocusEntryView.swift
//  STATIO
//
import SwiftUI

// MARK: - 몰입 진입: "문을 닫는다" — 완전한 전환 의식

struct FocusEntryView: View {
    var onStart: (FocusSubtype, String) -> Void
    var onDismiss: () -> Void
    
    @State private var selectedSubtype: FocusSubtype = .production
    @State private var focusTarget: String = ""
    @State private var isAppearing = false
    @FocusState private var isTargetFocused: Bool
    
    private let skin = ModeSkin(mode: .focus)
    
    var body: some View {
        ZStack {
            // 배경: 점점 어두워짐
            skin.backgroundColor
                .ignoresSafeArea()
                .opacity(isAppearing ? 1 : 0)
            
            VStack(spacing: 0) {
                Spacer()
                
                // 상단 질문
                VStack(spacing: 24) {
                    Image(systemName: "target")
                        .font(.system(size: 56))
                        .scaleEffect(isAppearing ? 1 : 0.3)
                        .opacity(isAppearing ? 1 : 0)
                    
                    Text("무엇에 몰입하시겠습니까?")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundStyle(skin.accentColor)
                        .opacity(isAppearing ? 1 : 0)
                        .offset(y: isAppearing ? 0 : 20)
                }
                .padding(.bottom, 40)
                
                // 집중 대상 입력
                VStack(spacing: 16) {
                    TextField("예: 블로그 초안 작성, 챕터 3 읽기...", text: $focusTarget)
                        .focused($isTargetFocused)
                        .font(.title3)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(skin.accentColor.opacity(focusTarget.isEmpty ? 0.2 : 0.6))
                                .frame(height: 1.5)
                                .animation(.easeInOut(duration: 0.4), value: focusTarget.isEmpty)
                        }
                        .opacity(isAppearing ? 1 : 0)
                    
                    // 서브타입 선택
                    Text("집중 유형")
                        .font(.caption)
                        .foregroundStyle(skin.accentColor.opacity(0.5))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .opacity(isAppearing ? 1 : 0)
                    
                    HStack(spacing: 8) {
                        ForEach(FocusSubtype.allCases, id: \.self) { subtype in
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedSubtype = subtype
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: subtype.icon)
                                        .font(.title3)
                                    Text(subtype.rawValue)
                                        .font(.caption)
                                        .fontWeight(selectedSubtype == subtype ? .bold : .regular)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(selectedSubtype == subtype ?
                                              skin.accentColor.opacity(0.15) :
                                              Color.white.opacity(0.05))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(
                                            selectedSubtype == subtype ?
                                            skin.accentColor.opacity(0.4) :
                                            Color.clear,
                                            lineWidth: 1.5
                                        )
                                )
                                .foregroundStyle(
                                    selectedSubtype == subtype ?
                                    skin.accentColor :
                                    Color.white.opacity(0.5)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .opacity(isAppearing ? 1 : 0)
                    .offset(y: isAppearing ? 0 : 10)
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // 시작 버튼 + 취소
                VStack(spacing: 16) {
                    Button {
                        let target = focusTarget.trimmingCharacters(in: .whitespacesAndNewlines)
                        onStart(selectedSubtype, target.isEmpty ? selectedSubtype.rawValue : target)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "target")
                            Text("몰입 시작")
                                .fontWeight(.bold)
                        }
                        .font(.title3)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(skin.accentColor)
                        )
                        .foregroundStyle(.black)
                    }
                    .opacity(isAppearing ? 1 : 0)
                    .scaleEffect(isAppearing ? 1 : 0.95)
                    
                    Button("취소") {
                        onDismiss()
                    }
                    .font(.callout)
                    .foregroundStyle(Color.white.opacity(0.3))
                    .opacity(isAppearing ? 1 : 0)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                isAppearing = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                isTargetFocused = true
            }
        }
    }
}

#Preview {
    FocusEntryView(onStart: { _, _ in }, onDismiss: {})
}
