//
//  OnboardingView.swift
//  STATIO
//
import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var page = 0
    
    private let accent = Color(hex: "6366F1")
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                if page > 0 {
                    HStack(spacing: 4) {
                        ForEach(1..<6, id: \.self) { i in
                            Capsule()
                                .fill(i <= page ? accent : Color.secondary.opacity(0.15))
                                .frame(width: i == page ? 28 : 8, height: 3)
                        }
                    }
                    .padding(.top, 56)
                    .animation(.spring(response: 0.4), value: page)
                }
                
                Spacer()
                
                if page == 0 {
                    introPage
                } else {
                    modePage(page)
                }
                
                Spacer()
                
                bottomBar
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
            }
        }
    }
    
    private var introPage: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle().stroke(accent.opacity(0.08), lineWidth: 1).frame(width: 160, height: 160)
                Circle().stroke(accent.opacity(0.12), lineWidth: 1).frame(width: 120, height: 120)
                Circle()
                    .trim(from: 0, to: 0.75)
                    .stroke(AngularGradient(colors: [Color(hex: "FFB800"),Color(hex: "00D4AA"),Color(hex: "FF9A76"),Color(hex: "C4B5FD")],center:.center),style:StrokeStyle(lineWidth:2,lineCap:.round))
                    .frame(width:140,height:140).rotationEffect(.degrees(-90))
                Text("STATIO")
                    .font(.custom("AvenirNext-UltraLight", size: 26)).foregroundStyle(accent)
            }
            Text("30분 단위로\n당신의 하루를 설계하세요")
                .font(.title3).fontWeight(.medium).multilineTextAlignment(.center).lineSpacing(6)
        }.padding(.horizontal, 32)
    }
    
    private func modePage(_ p: Int) -> some View {
        let modes: [(String, String, Color)] = [
            ("text.bubble", "정리\n머릿속 생각을 밖으로 쏟아내세요", Color(hex: "FFB800")),
            ("target", "몰입\n오직 하나에만 완전히 집중하세요", Color(hex: "00D4AA")),
            ("leaf", "충전\n의도된 휴식으로 충전하세요", Color(hex: "FF9A76")),
            ("sparkles", "성찰\n생각을 글로 정리하는 시간", Color(hex: "C4B5FD")),
        ]
        let m = modes[p-1]
        return VStack(spacing: 28) {
            ZStack {
                Circle().fill(m.2.opacity(0.06)).frame(width: 140, height: 140)
                Image(systemName: m.0).font(.system(size: 48, weight: .light)).foregroundStyle(m.2)
            }
            Text(m.1).font(.title3).fontWeight(.medium).multilineTextAlignment(.center).lineSpacing(8).foregroundStyle(.primary)
        }.padding(.horizontal, 32)
    }
    
    private var bottomBar: some View {
        VStack(spacing: 12) {
            if page < 4 {
                Button { withAnimation(.easeInOut(duration: 0.3)) { page += 1 } } label: {
                    Text(page == 0 ? "시작하기" : "다음").font(.headline).fontWeight(.semibold)
                        .frame(maxWidth: .infinity).padding(.vertical, 17)
                        .background(accent).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 16))
                }
                Button("건너뛰기") { hasCompletedOnboarding = true }.font(.callout).foregroundStyle(.secondary.opacity(0.6))
            } else {
                Button { hasCompletedOnboarding = true } label: {
                    Text("STATIO 시작하기").font(.headline).fontWeight(.semibold)
                        .frame(maxWidth: .infinity).padding(.vertical, 17)
                        .background(accent).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }
}
