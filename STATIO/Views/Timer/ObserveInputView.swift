import SwiftUI

struct ObserveInputView: View {
    @ObservedObject var sessionStore: SessionStore
    @ObservedObject var timerVM: TimerViewModel
    @State private var reflectionText = ""
    @FocusState private var isFocused: Bool
    private let accent = Color(hex: "C4B5FD")

    private var clearThoughts: [Thought] {
        sessionStore.todayBlocks().filter { $0.mode == .clear }.flatMap { $0.thoughts }
    }

    var body: some View {
        let elapsed = max(timerVM.totalSeconds - timerVM.remainingSeconds, 0)
        let idx = clearThoughts.isEmpty ? 0 : (elapsed / 6) % clearThoughts.count

        VStack(spacing: 16) {
            if clearThoughts.isEmpty {
                Text("지금 떠오르는 생각을\n자유롭게 적어보세요")
                    .font(.callout).foregroundStyle(.white.opacity(0.6)).multilineTextAlignment(.center)
            } else {
                VStack(spacing: 6) {
                    Text("\"\(clearThoughts[idx].content)\"")
                        .font(.callout).fontWeight(.medium)
                        .foregroundStyle(.white).multilineTextAlignment(.center).lineSpacing(4)
                        .frame(maxWidth: 280).id(idx)
                    HStack(spacing: 4) {
                        ForEach(0..<min(clearThoughts.count, 8), id: \.self) { i in
                            Circle().fill(i == idx ? accent : accent.opacity(0.2)).frame(width: 4, height: 4)
                        }
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: idx)
            }

            VStack(spacing: 8) {
                TextField("떠오르는 대로 적어보세요...", text: $reflectionText, axis: .vertical)
                    .focused($isFocused).lineLimit(2...3).font(.callout).foregroundStyle(.white).padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.08)))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(accent.opacity(0.3), lineWidth: 1))
                if !reflectionText.isEmpty {
                    HStack { Spacer(); Button { addEntry() } label: { Label("기록", systemImage: "plus.circle").font(.caption).foregroundStyle(accent) } }
                }
            }
            BreathingCircle().padding(.top, 4)
        }
    }

    private func addEntry() {
        let t = reflectionText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        sessionStore.addReflectEntry(t); reflectionText = ""
        HapticManager.shared.thoughtAdded()
    }
}

struct BreathingCircle: View {
    @State private var s: CGFloat = 1.0
    var body: some View {
        Circle().stroke(Color(hex: "C4B5FD").opacity(0.25), lineWidth: 1)
            .frame(width: 60, height: 60).scaleEffect(s)
            .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: s)
            .onAppear { s = 1.3 }
    }
}
