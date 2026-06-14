//
//  RestInputView.swift
//  STATIO — 충전
//
import SwiftUI

struct RestInputView: View {
    @ObservedObject var sessionStore: SessionStore
    @State private var selectedAction: RestAction? = nil
    @State private var activeStep = 0
    @State private var selectedEmotion: EmotionTag? = nil
    @State private var energyLevel: Double = 3
    @State private var emotionNote = ""
    @State private var selectedCard: EmotionCard? = nil
    
    private let warmColor = Color(hex: "FF9A76")
    private var subtype: RestSubtype { sessionStore.currentBlock?.restSubtype ?? .cognitive }
    
    var body: some View {
        switch subtype {
        case .cognitive:
            if let action = selectedAction { guidedActionView(action) }
            else { actionPicker }
        case .emotional:
            if let card = selectedCard { emotionInputView(card) }
            else { emotionCardList }
        }
    }
    
    // MARK: 인지 충전 액션 선택
    private var actionPicker: some View {
        VStack(spacing: 20) {
            Text("잠시 몸을 돌볼까요?").font(.headline).fontWeight(.medium).foregroundStyle(warmColor)
            VStack(spacing: 8) {
                ForEach(RestAction.all, id: \.title) { a in
                    Button { withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { selectedAction = a; activeStep = 0 } } label: {
                        HStack(spacing: 14) {
                            ZStack { Circle().fill(warmColor.opacity(0.08)).frame(width: 44, height: 44); Image(systemName: a.symbol).font(.title3).foregroundStyle(warmColor) }
                            VStack(alignment: .leading, spacing: 2) { Text(a.title).font(.callout).fontWeight(.medium); Text(a.duration).font(.caption).foregroundStyle(.secondary) }
                            Spacer(); Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
                        }.padding(12).background(RoundedRectangle(cornerRadius: 14).fill(Color(.systemBackground).opacity(0.5)))
                    }.buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: 가이드 액션
    private func guidedActionView(_ action: RestAction) -> some View {
        let steps = action.steps, current = steps[activeStep]
        return VStack(spacing: 24) {
            HStack { Button { withAnimation { selectedAction = nil } } label: { Image(systemName: "chevron.left").font(.callout); Text("목록").font(.callout) }.foregroundStyle(warmColor.opacity(0.5)); Spacer() }
            HStack(spacing: 4) { ForEach(0..<steps.count, id: \.self) { i in Capsule().fill(i <= activeStep ? warmColor : warmColor.opacity(0.15)).frame(width: i == activeStep ? 20 : 6, height: 3) } }.animation(.spring(response: 0.3), value: activeStep)
            ZStack { Circle().fill(warmColor.opacity(0.08)).frame(width: 88, height: 88); Image(systemName: action.symbol).font(.system(size: 34, weight: .light)).foregroundStyle(warmColor) }
            VStack(spacing: 8) { Text("\(activeStep + 1). \(current.title)").font(.headline).fontWeight(.semibold).foregroundStyle(warmColor); Text(current.detail).font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center).lineSpacing(6).frame(maxWidth: 280) }
            if activeStep < steps.count - 1 {
                Button { withAnimation { activeStep += 1 } } label: { Text("다음 ▸").font(.callout).fontWeight(.medium).foregroundStyle(warmColor).padding(.horizontal, 24).padding(.vertical, 10).background(Capsule().fill(warmColor.opacity(0.1))) }
            } else { VStack(spacing: 16) { Text("잘하셨어요!").font(.callout).foregroundStyle(warmColor); emotionPicker; energySlider } }
        }
    }
    
    // MARK: 정서 카드 목록
    private var emotionCardList: some View {
        VStack(spacing: 24) {
            Text("마음을 돌볼까요?").font(.headline).fontWeight(.medium).foregroundStyle(warmColor)
            VStack(spacing: 8) {
                ForEach(EmotionCard.all, id: \.title) { card in
                    Button { selectedCard = card; emotionNote = "" } label: {
                        HStack(spacing: 12) {
                            ZStack { Circle().fill(warmColor.opacity(0.08)).frame(width: 40, height: 40); Image(systemName: card.symbol).font(.callout).foregroundStyle(warmColor) }
                            VStack(alignment: .leading, spacing: 2) { Text(card.title).font(.callout).fontWeight(.medium); Text(card.hint).font(.caption).foregroundStyle(.secondary) }
                            Spacer(); Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
                        }.padding(14).background(RoundedRectangle(cornerRadius: 14).fill(Color(.systemBackground).opacity(0.5)))
                    }.buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: 정서 입력
    private func emotionInputView(_ card: EmotionCard) -> some View {
        VStack(spacing: 20) {
            HStack { Button { selectedCard = nil; emotionNote = "" } label: { Image(systemName: "chevron.left").font(.callout); Text("돌아가기").font(.callout) }.foregroundStyle(warmColor.opacity(0.5)); Spacer() }
            ZStack { Circle().fill(warmColor.opacity(0.08)).frame(width: 64, height: 64); Image(systemName: card.symbol).font(.title2).foregroundStyle(warmColor) }
            Text(card.title).font(.headline).foregroundStyle(warmColor)
            TextField(card.hint, text: $emotionNote, axis: .vertical).lineLimit(3...5).font(.callout).padding(14).background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemBackground).opacity(0.5)))
            emotionPicker; energySlider
        }
    }
    
    // MARK: 공통
    private var emotionPicker: some View {
        VStack(spacing: 8) {
            Text("지금 기분은?").font(.caption).foregroundStyle(.secondary)
            HStack(spacing: 12) { ForEach(EmotionTag.allCases, id: \.self) { tag in Button { selectedEmotion = tag } label: { Text(tag.rawValue).font(.title3).padding(8).background(Circle().fill(selectedEmotion == tag ? warmColor.opacity(0.15):Color.clear)).overlay(Circle().stroke(selectedEmotion == tag ? warmColor.opacity(0.3):Color.clear, lineWidth: 1.5)) }.buttonStyle(.plain) } }
        }
    }
    private var energySlider: some View {
        VStack(spacing: 6) {
            Text("에너지: \(Int(energyLevel))/5").font(.caption).foregroundStyle(.secondary)
            HStack(spacing: 8) { ForEach(1...5, id: \.self) { l in Button { energyLevel = Double(l) } label: { Circle().fill(energyLevel >= Double(l) ? warmColor : warmColor.opacity(0.15)).frame(width: 20, height: 20) }.buttonStyle(.plain) } }
        }
    }
}

// MARK: - 액션

struct RestAction {
    let symbol: String; let title: String; let duration: String; let steps: [ActionStep]
    static let all: [RestAction] = [
        RestAction(symbol: "eye.slash", title: "눈 감기", duration: "2분", steps: [
            ActionStep("편안한 자세", "의자에 등을 기대고 발을 바닥에 평평하게 두세요."),
            ActionStep("눈 감기", "천천히 눈을 감으세요. 눈꺼풀 뒤의 어둠을 느껴보세요."),
            ActionStep("5회 호흡", "4초 들이쉬고 2초 멈추고 6초 내쉽니다. 5회 반복."),
            ActionStep("머무르기", "생각이 떠오르면 지나가게 두고 호흡으로 돌아옵니다."),
        ]),
        RestAction(symbol: "figure.mind.and.body", title: "목·어깨 스트레칭", duration: "3분", steps: [
            ActionStep("목 좌우", "턱을 가슴 쪽으로 당기고 10초. 천장을 보며 뒤로 10초. 2회."),
            ActionStep("목 기울이기", "오른쪽 귀를 오른쪽 어깨로 15초. 반대도 동일."),
            ActionStep("어깨 올리기", "어깨를 귀까지 올리고 5초 긴장 후 한 번에 내립니다. 3회."),
            ActionStep("어깨 돌리기", "앞으로 5번, 뒤로 5번 천천히 돌립니다."),
        ]),
        RestAction(symbol: "lungs", title: "4-7-8 호흡법", duration: "3분", steps: [
            ActionStep("준비", "등을 곧게 펴고 편안히 앉습니다."),
            ActionStep("내쉬기", "입으로 숨을 완전히 내쉽니다."),
            ActionStep("들이쉬기(4초)", "코로 4초간 들이쉽니다."),
            ActionStep("멈추기(7초)", "숨을 참고 7초를 셉니다."),
            ActionStep("내쉬기(8초)", "입으로 8초간 내쉽니다. 3사이클 반복."),
        ]),
        RestAction(symbol: "figure.walk", title: "자리 산책", duration: "5분", steps: [
            ActionStep("일어나기", "의자에서 천천히 일어나 안정적으로 섭니다."),
            ActionStep("느린 걷기", "발바닥이 바닥에 닿고 떨어지는 감각을 느끼며 천천히."),
            ActionStep("호흡 맞추기", "세 걸음 들이쉬고 세 걸음 내쉬며 걸어보세요."),
            ActionStep("멈춰 서기", "창가에 30초간 서서 몸의 무게를 느껴보세요."),
        ]),
    ]
}
struct ActionStep { let title: String; let detail: String; init(_ t: String, _ d: String) { self.title = t; self.detail = d } }

struct EmotionCard {
    let symbol: String; let title: String; let hint: String
    static let all: [EmotionCard] = [
        EmotionCard(symbol: "cloud.heavyrain", title: "오늘 힘들었던 것", hint: "털어놓고 가볍게"),
        EmotionCard(symbol: "heart.text.square", title: "감사한 것 3가지", hint: "작은 것도 괜찮아요"),
        EmotionCard(symbol: "bubble.left.and.bubble.right", title: "나에게 하는 말", hint: "스스로에게 건네는 위로"),
    ]
}
