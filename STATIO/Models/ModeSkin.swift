//
//  ModeSkin.swift
//  STATIO
//
import SwiftUI

// MARK: - 모드별 스킨 정의 (색상·소리·움직임)

struct ModeSkin {
    let mode: CognitiveMode
    
    // MARK: 배경색
    var backgroundColor: Color {
        switch mode {
        case .clear:   return Color(hex: "FAFAFA")
        case .focus:   return Color(hex: "1A1A2E")
        case .rest:    return Color(hex: "FFF5E6")
        case .observe: return Color(hex: "0D0221")
        }
    }
    
    // MARK: 액센트 컬러
    var accentColor: Color {
        switch mode {
        case .clear:   return Color(hex: "FFB800")
        case .focus:   return Color(hex: "00D4AA")
        case .rest:    return Color(hex: "FF9A76")
        case .observe: return Color(hex: "6366F1")
        }
    }
    
    // MARK: 카드용 배경색 (대시보드 버튼 등 밝은 배경 위에서 사용)
    var cardBackgroundColor: Color {
        accentColor.opacity(0.08)
    }
    var timerFont: Font {
        switch mode {
        case .clear:   return .system(size: 64, weight: .bold, design: .monospaced)
        case .focus:   return .system(size: 64, weight: .bold, design: .monospaced)
        case .rest:    return .system(size: 48, weight: .light, design: .monospaced)
        case .observe: return .system(size: 56, weight: .thin, design: .monospaced)
        }
    }
    
    // MARK: 타이머 색상
    var timerColor: Color {
        switch mode {
        case .clear:   return Color(hex: "1A1A2E")
        case .focus:   return Color(hex: "00D4AA")
        case .rest:    return Color(hex: "FF9A76")
        case .observe: return Color(hex: "C4B5FD")
        }
    }
    
    // MARK: 타이머 불투명도
    var timerOpacity: Double {
        switch mode {
        case .observe: return 0.85
        default:       return 1.0
        }
    }
    
    // MARK: 상태바 스타일
    var statusBarStyle: UIStatusBarStyle {
        switch mode {
        case .clear:   return .darkContent
        case .focus:   return .lightContent
        case .rest:    return .darkContent
        case .observe: return .lightContent
        }
    }
    
    // MARK: 상태바 숨김 여부
    var hidesStatusBar: Bool {
        switch mode {
        case .focus, .observe: return true
        default:               return false
        }
    }
    
    // MARK: 배경 그라데이션 (Rest, Observe 전용)
    var gradientColors: [Color] {
        switch mode {
        case .rest:    return [Color(hex: "FFF5E6"), Color(hex: "FFE0D0")]
        case .observe: return [Color(hex: "0D0221"), Color(hex: "1A0A3E"), Color(hex: "2D1B69")]
        default:       return []
        }
    }
}

// MARK: - Hex Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
