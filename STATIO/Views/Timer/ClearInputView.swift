//
//  ClearInputView.swift
//  STATIO
//
import SwiftUI

// MARK: - Clear 모드 입력: 생각 쏟아내기

struct ClearInputView: View {
    @ObservedObject var sessionStore: SessionStore
    @State private var thoughtText = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            // 생각 리스트
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(sessionStore.currentBlock?.thoughts ?? []) { thought in
                            ThoughtRow(
                                thought: thought,
                                onToggle: { sessionStore.toggleThought(thought.id) },
                                onDelete: { sessionStore.deleteThought(thought.id) }
                            )
                        }
                    }
                    .padding(.horizontal, 4)
                    
                    // 스크롤 앵커
                    Color.clear
                        .frame(height: 1)
                        .id("bottom")
                }
                .onChange(of: sessionStore.currentBlock?.thoughts.count) { _, _ in
                    withAnimation { proxy.scrollTo("bottom") }
                }
            }
            .frame(maxHeight: 220)
            
            // 입력창
            HStack(spacing: 12) {
                TextField("머릿속 생각을 쏟아내세요...", text: $thoughtText)
                    .focused($isFocused)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemBackground))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "FFB800").opacity(0.3), lineWidth: 1)
                    )
                    .onSubmit {
                        addThought()
                    }
                
                Button {
                    addThought()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title)
                        .foregroundStyle(
                            thoughtText.isEmpty ?
                            Color(hex: "FFB800").opacity(0.3) :
                            Color(hex: "FFB800")
                        )
                }
                .disabled(thoughtText.isEmpty)
            }
        }
        .onAppear { isFocused = true }
    }
    
    private func addThought() {
        let trimmed = thoughtText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        sessionStore.addThought(trimmed)
        thoughtText = ""
        HapticManager.shared.thoughtAdded()
    }
}

// MARK: 생각 행

struct ThoughtRow: View {
    let thought: Thought
    var onToggle: () -> Void
    var onDelete: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: thought.isProcessed ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(thought.isProcessed ? Color(hex: "FFB800") : Color.secondary.opacity(0.5))
            }
            
            Text(thought.content)
                .font(.callout)
                .strikethrough(thought.isProcessed)
                .foregroundStyle(thought.isProcessed ? Color.secondary : (colorScheme == .dark ? .white : .primary))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(Color.secondary.opacity(0.4))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.white.opacity(0.8))
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: thought.isProcessed)
    }
}
