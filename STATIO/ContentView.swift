//
//  ContentView.swift
//  STATIO
//
import SwiftUI

struct ContentView: View {
    @StateObject private var sessionStore = SessionStore()
    @StateObject private var timerVM: TimerViewModel
    @State private var selectedTab: Tab = .today
    @State private var showModeSelector = false
    @State private var showEndReview = false
    @State private var pendingMode: CognitiveMode?
    @State private var showCancelAlert = false
    @State private var showStartConfirm = false
    @State private var startConfirmMode: CognitiveMode?
    
    enum Tab: String, CaseIterable {
        case today    = "오늘"
        case pomodoro = "포모도르"
        case timeline = "기록"
        
        var icon: String {
            switch self {
            case .today:    return "sun.max"
            case .pomodoro: return "timer"
            case .timeline: return "calendar"
            }
        }
    }
    
    init() {
        let store = SessionStore()
        _sessionStore = StateObject(wrappedValue: store)
        _timerVM = StateObject(wrappedValue: TimerViewModel(sessionStore: store))
    }
    
    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                // 탭 1: 오늘
                TodayDashboardView(
                    sessionStore: sessionStore,
                    timerVM: timerVM,
                    onStartMode: { startMode($0) },
                    onCancelBlock: { showCancelAlert = true }
                )
                .tabItem {
                    Label(Tab.today.rawValue, systemImage: Tab.today.icon)
                }
                .tag(Tab.today)
                
                // 탭 2: 시계
                ModeContainerView(
                    timerVM: timerVM,
                    sessionStore: sessionStore,
                    onBlockEnded: { timerVM.stop(); showEndReview = true }
                )
                .tabItem {
                    Label(Tab.pomodoro.rawValue, systemImage: Tab.pomodoro.icon)
                }
                .tag(Tab.pomodoro)
                
                // 탭 3: 타임라인
                TimelineView(sessionStore: sessionStore)
                    .tabItem {
                        Label(Tab.timeline.rawValue, systemImage: Tab.timeline.icon)
                    }
                    .tag(Tab.timeline)
            }
            .tint(tabAccentColor)
            
            // 모드 선택 시트
            if showModeSelector, let pending = pendingMode {
                ModeSelectorView(
                    mode: pending,
                    onSelect: { mode, subtype in
                        showModeSelector = false
                        pendingMode = nil
                        startTimer(mode: mode, subtype: subtype)
                    },
                    onDismiss: {
                        showModeSelector = false
                        pendingMode = nil
                    }
                )
                .transition(.opacity)
                .zIndex(10)
            }
            
            // 종료 리뷰 시트
            if showEndReview {
                EndReviewView(
                    timerVM: timerVM,
                    sessionStore: sessionStore,
                    onDismiss: {
                        showEndReview = false
                        selectedTab = .today
                    }
                )
                .transition(.opacity)
                .zIndex(10)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showModeSelector)
        .animation(.easeInOut(duration: 0.3), value: showEndReview)
        .alert("세션을 중단하시겠습니까?", isPresented: $showCancelAlert) {
            Button("중단하기", role: .destructive) {
                timerVM.emergencyInterrupt(reason: "사용자 취소", trigger: .shake)
            }
            Button("계속하기", role: .cancel) {}
        } message: {
            Text("현재 진행 중인 \(timerVM.currentMode?.rawValue ?? "") 세션이 중단됩니다.")
        }
        .alert("\(startConfirmMode?.rawValue ?? "") 시작", isPresented: $showStartConfirm) {
            Button("시작하기") {
                if let mode = startConfirmMode {
                    startTimer(mode: mode, subtype: nil)
                    startConfirmMode = nil
                }
            }
            Button("취소", role: .cancel) {
                startConfirmMode = nil
            }
        } message: {
            Text("\(startConfirmMode?.durationLabel ?? "") 동안 \(startConfirmMode?.description ?? "") 시작할까요?")
        }
    }
    
    // MARK: 탭바 액센트 (현재 모드에 따라)
    private var tabAccentColor: Color {
        if let mode = timerVM.currentMode {
            return ModeSkin(mode: mode).accentColor
        }
        return Color(hex: "6366F1")
    }
    
    // MARK: 모드 선택 플로우
    private func startMode(_ mode: CognitiveMode) {
        // 이미 진행 중이면 새 세션 시작하지 않고 타이머 탭으로만 이동
        guard !timerVM.isRunning else {
            selectedTab = .pomodoro
            return
        }
        
        // Focus/Rest는 서브타입 선택 필요
        switch mode {
        case .focus, .rest:
            pendingMode = mode
            showModeSelector = true
        case .clear, .observe:
            // 서브메뉴 없는 모드는 확인 팝업
            startConfirmMode = mode
            showStartConfirm = true
        }
    }
    
    private func startTimer(mode: CognitiveMode, subtype: Any?) {
        switch mode {
        case .focus:
            let focusSubtype = subtype as? FocusSubtype ?? .production
            timerVM.start(mode: mode, focusSubtype: focusSubtype, focusTarget: focusSubtype.rawValue)
        case .rest:
            let restSubtype = subtype as? RestSubtype ?? .cognitive
            timerVM.start(mode: mode, restSubtype: restSubtype)
        case .clear:
            timerVM.start(mode: mode)
        case .observe:
            timerVM.start(mode: mode, observePrompt: "지금 이 순간, 무엇이 떠오르나요?")
        }
        selectedTab = .pomodoro
        HapticManager.shared.blockStarted()
    }
}

