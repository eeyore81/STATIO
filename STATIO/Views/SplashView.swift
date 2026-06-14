//
//  SplashView.swift
//  STATIO
//
import SwiftUI

struct SplashView: View {
    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0
    @State private var ringRotation: Double = 0
    @State private var ringProgress: CGFloat = 0
    @State private var textOffset: CGFloat = 30
    @State private var dotProgress: [CGFloat] = [0, 0, 0, 0]
    @State private var phase = 0
    
    private let modeColors: [Color] = [
        Color(hex: "FFB800"),  // Clear
        Color(hex: "00D4AA"),  // Focus
        Color(hex: "FF9A76"),  // Rest
        Color(hex: "C4B5FD"),  // Observe
    ]
    
    var onComplete: () -> Void
    
    var body: some View {
        ZStack {
            // 배경
            Color(hex: "0D0D1A").ignoresSafeArea()
            
            // 배경 원 (정거장 플랫폼)
            ZStack {
                // 큰 원 - 트랙
                Circle()
                    .stroke(Color.white.opacity(0.04), lineWidth: 1)
                    .frame(width: 220, height: 220)
                
                Circle()
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
                    .frame(width: 160, height: 160)
                
                // 회전하는 트랙 링
                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(
                        AngularGradient(
                            colors: modeColors,
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                    )
                    .frame(width: 190, height: 190)
                    .rotationEffect(.degrees(ringRotation))
                
                // 정거장 점 4개 (각 모드)
                ForEach(0..<4, id: \.self) { i in
                    let angle = Double(i) * 90 - 90
                    let x = cos(angle * .pi / 180) * 95
                    let y = sin(angle * .pi / 180) * 95
                    
                    Circle()
                        .fill(modeColors[i])
                        .frame(width: 8, height: 8)
                        .scaleEffect(dotProgress[i])
                        .offset(x: x, y: y)
                }
                
                // 중앙
                VStack(spacing: 2) {
                    Text("STATIO")
                        .font(.custom("AvenirNext-UltraLight", size: 36))
                        .foregroundStyle(.white)
                        .kerning(8)
                    
                    Text("30분, 당신의 리듬")
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.4))
                        .kerning(2)
                }
                .offset(y: textOffset)
                .opacity(opacity)
            }
        }
        .onAppear {
            animate()
        }
    }
    
    private func animate() {
        // Phase 1: 링이 그려지며 회전 (0.0 ~ 0.6s)
        withAnimation(.easeOut(duration: 0.8)) {
            ringProgress = 0.85
            ringRotation = 180
        }
        
        // Phase 2: 점들이 하나씩 나타남 (0.4 ~ 1.2s)
        for i in 0..<4 {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.4 + Double(i) * 0.15)) {
                dotProgress[i] = 1.0
            }
        }
        
        // Phase 3: 텍스트 등장 (0.8 ~ 1.4s)
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8)) {
            opacity = 1
            textOffset = 0
        }
        
        // Phase 4: 완료 (2.2s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            withAnimation(.easeInOut(duration: 0.3)) {
                opacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                onComplete()
            }
        }
    }
}
