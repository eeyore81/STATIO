//
//  ModeContainerView.swift
//  STATIO
//
import SwiftUI

// MARK: - 통합 타이머 컨테이너 (하나의 뼈대, 네 개의 얼굴)

struct ModeContainerView: View {
    @ObservedObject var timerVM: TimerViewModel
    @ObservedObject var sessionStore: SessionStore
    var onBlockEnded: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var showInterruptAlert = false
    @State private var isPaused = false
    @State private var keyboardHeight: CGFloat = 0
    
    var body: some View {
        ZStack {
            backgroundLayer
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.4), value: timerVM.currentMode)
            
            if let mode = timerVM.currentMode, timerVM.isActive {
                activeTimerView(mode)
                    .padding(.bottom, keyboardHeight)
                    .animation(.easeOut(duration: 0.25), value: keyboardHeight)
            } else {
                emptyStateView
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardHeight = -85
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardHeight = 0
        }
        .alert("세션을 중단하시겠습니까?", isPresented: $showInterruptAlert) {
            Button("중단하기", role: .destructive) {
                timerVM.emergencyInterrupt(reason: "사용자 중단", trigger: .shake)
            }
            Button("계속하기", role: .cancel) {}
        } message: {
            Text("중단된 세션은 기록에 남습니다.")
        }
        .onChange(of: timerVM.isRunning) { _, running in
            if !running && timerVM.remainingSeconds == 0 && timerVM.currentMode != nil {
                onBlockEnded()
            }
        }
    }
    
    // MARK: 배경
    @ViewBuilder
    private var backgroundLayer: some View {
        if let mode = timerVM.currentMode {
            switch mode {
            case .clear:
                (colorScheme == .dark ? Color(hex: "1C1C1E") : Color(hex: "FAFAFA"))
                    .ignoresSafeArea()
            case .focus:
                ModeSkin(mode: mode).backgroundColor
            case .rest:
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [Color(hex: "2C2416"), Color(hex: "1A1410")]
                        : ModeSkin(mode: mode).gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            case .observe:
                ZStack {
                    LinearGradient(
                        colors: ModeSkin(mode: mode).gradientColors,
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    StarfieldView()
                }
            }
        } else {
            Color(.systemGroupedBackground)
        }
    }
    
    // MARK: 액티브 타이머 (통합 레이아웃)
    private func activeTimerView(_ mode: CognitiveMode) -> some View {
        VStack(spacing: 0) {
            if ModeSkin(mode: mode).hidesStatusBar {
                Color.clear.frame(height: 54)
            }
            
            timerDisplay(mode)
                .padding(.top, 100)
            
            if isPaused {
                Text("일시정지")
                    .font(.caption).foregroundStyle(.secondary)
                    .padding(.top, 8)
            }
            
            modeInputArea(mode)
                .padding(.top, 24)
            
            Spacer(minLength: 16)
            
            // 컨트롤 버튼
            HStack(spacing: 10) {
                Spacer()
                let accent = ModeSkin(mode: mode).accentColor
                let fill = colorScheme == .dark ? Color.black.opacity(0.5) : Color.white.opacity(0.9)
                let border = accent.opacity(0.4)
                Button {
                    isPaused.toggle()
                    if isPaused { timerVM.pause() } else { timerVM.resume() }
                } label: {
                    Label(isPaused ? "재개" : "일시정지", systemImage: isPaused ? "play.fill" : "pause.fill")
                        .font(.caption).fontWeight(.semibold)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Capsule().fill(fill))
                        .overlay(Capsule().stroke(border, lineWidth: 1))
                        .foregroundStyle(accent)
                }
                
                Button {
                    showInterruptAlert = true
                } label: {
                    Label("중단", systemImage: "stop.fill")
                        .font(.caption).fontWeight(.semibold)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Capsule().fill(fill))
                        .overlay(Capsule().stroke(border, lineWidth: 1))
                        .foregroundStyle(accent.opacity(0.55))
                }
                Spacer()
            }
            .padding(.bottom, 50)
        }
        .padding(.horizontal, 24)
    }
    
    // MARK: 타이머 디스플레이
    private func timerDisplay(_ mode: CognitiveMode) -> some View {
        let skin = ModeSkin(mode: mode)
        let adaptiveTimerColor: Color = (mode == .clear && colorScheme == .dark)
            ? Color(hex: "E8E8E8")
            : skin.timerColor
        return VStack(spacing: 8) {
            Image(systemName: mode.icon)
                .font(.title)
                .foregroundStyle(adaptiveTimerColor.opacity(skin.timerOpacity))
            
            Text(mode.rawValue)
                .font(.subheadline)
                .foregroundStyle(adaptiveTimerColor.opacity(skin.timerOpacity))
            
            Text(timerVM.remainingFormatted)
                .font(skin.timerFont)
                .foregroundStyle(adaptiveTimerColor)
                .opacity(skin.timerOpacity)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(.none, value: timerVM.remainingFormatted)
            
            // 프로그레스 바
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(skin.timerColor.opacity(0.1))
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(skin.timerColor.opacity(skin.timerOpacity * 0.6))
                        .frame(width: geo.size.width * timerVM.progress, height: 4)
                        .animation(.linear(duration: 0.3), value: timerVM.progress)
                }
            }
            .frame(height: 4)
            .frame(maxWidth: 200)
        }
    }
    
    // MARK: 모드별 입력 영역
    @ViewBuilder
    private func modeInputArea(_ mode: CognitiveMode) -> some View {
        switch mode {
        case .clear:
            ClearInputView(sessionStore: sessionStore)
        case .focus:
            FocusInputView(sessionStore: sessionStore)
        case .rest:
            RestInputView(sessionStore: sessionStore)
        case .observe:
            ObserveInputView(sessionStore: sessionStore, timerVM: timerVM)
        }
    }
    
    // MARK: 빈 상태
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "hourglass")
                .font(.system(size: 48))
                .foregroundStyle(.secondary.opacity(0.3))
            Text("아직 시작된 세션이 없어요")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Text("오늘 탭에서 모드를 선택해 시작하세요")
                .font(.caption)
                .foregroundStyle(.secondary.opacity(0.6))
        }
    }
}

// MARK: - 우주 별무리 + 별똥별 (Observe 모드)

struct StarfieldView: View {
    @State private var shootingStarPhase: CGFloat = 0
    
    // 고정된 별들 (40개)
    private let stars: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] = {
        (0..<40).map { _ in (
            CGFloat.random(in: 0.02...0.98),
            CGFloat.random(in: 0.02...0.98),
            CGFloat.random(in: 0.8...2.5),
            Double.random(in: 0.15...0.5)
        )}
    }()
    
    // 별똥별: 3개
    private let shootingStars: [(startX: CGFloat, startY: CGFloat, delay: Double)] = [
        (0.15, 0.10, 0.0),
        (0.55, 0.25, 4.0),
        (0.80, 0.05, 8.0),
    ]
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            
            ZStack {
                // 정적 별들
                ForEach(0..<stars.count, id: \.self) { i in
                    let s = stars[i]
                    Circle()
                        .fill(Color.white.opacity(s.opacity))
                        .frame(width: s.size, height: s.size)
                        .position(x: s.x * w, y: s.y * h)
                }
                
                // 별똥별들
                ForEach(0..<shootingStars.count, id: \.self) { i in
                    let star = shootingStars[i]
                    ShootingStar(
                        startX: star.startX * w,
                        startY: star.startY * h,
                        canvasWidth: w,
                        canvasHeight: h,
                        delay: star.delay
                    )
                }
            }
        }
    }
}

// MARK: 별똥별 하나

struct ShootingStar: View {
    let startX: CGFloat
    let startY: CGFloat
    let canvasWidth: CGFloat
    let canvasHeight: CGFloat
    let delay: Double
    
    @State private var progress: CGFloat = 0
    
    var body: some View {
        let dx: CGFloat = canvasWidth * 0.3
        let dy: CGFloat = canvasHeight * 0.5
        
        ZStack {
            // 꼬리 (그라데이션 라인)
            Path { path in
                let tailLen: CGFloat = 60
                let x = startX + dx * progress
                let y = startY + dy * progress
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x - tailLen * 0.6, y: y - tailLen * 0.6))
            }
            .stroke(
                LinearGradient(
                    colors: [.white.opacity(0.7), .white.opacity(0)],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
            )
            
            // 머리 (밝은 점)
            Circle()
                .fill(Color.white)
                .frame(width: 3, height: 3)
                .position(x: startX + dx * progress, y: startY + dy * progress)
        }
        .opacity(progress < 0.95 ? 1 : max(0, (1 - progress) * 20))
        .onAppear {
            withAnimation(
                .easeOut(duration: 1.5).delay(delay)
            ) {
                progress = 1.0
            }
        }
        .onChange(of: progress) { _, newValue in
            if newValue >= 1.0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                    progress = 0
                    withAnimation(.easeOut(duration: 1.5)) {
                        progress = 1.0
                    }
                }
            }
        }
    }
}
