//
//  CognitiveMode.swift
//  STATIO
//
import Foundation
import SwiftUI

// MARK: - 4대 인지 모드

enum CognitiveMode: String, CaseIterable, Codable, Identifiable {
    case clear = "정리"
    case focus = "몰입"
    case rest  = "충전"
    case observe = "성찰"
    
    var id: String { rawValue }
    
    // MARK: SF Symbol
    var icon: String {
        switch self {
        case .clear:   return "text.bubble"
        case .focus:   return "target"
        case .rest:    return "leaf"
        case .observe: return "sparkles"
        }
    }
    
    // MARK: 영문명
    var englishName: String {
        switch self {
        case .clear:   return "Clear"
        case .focus:   return "Focus"
        case .rest:    return "Rest"
        case .observe: return "Observe"
        }
    }
    
    // MARK: 설명
    var description: String {
        switch self {
        case .clear:   return "머릿속을 밖으로 쏟아내는 시간"
        case .focus:   return "하나에 완전히 몰입하는 시간"
        case .rest:    return "몸과 마음을 능동적으로 충전하는 시간"
        case .observe: return "생각을 글로 정리하며 성찰하는 시간"
        }
    }
    
    // MARK: 추천 다음 모드
    var recommendedNext: CognitiveMode {
        switch self {
        case .clear:   return .focus
        case .focus:   return .rest
        case .rest:    return .focus
        case .observe: return .clear
        }
    }
    
    // MARK: 기본 세션 시간 (초)
    var defaultDuration: TimeInterval {
        switch self {
        case .clear:   return 600   // 10분 — 머릿속 쏟아내기는 짧게
        case .focus:   return 1800  // 30분
        case .rest:    return 1800  // 30분
        case .observe: return 1800  // 30분
        }
    }
    
    var durationLabel: String {
        let minutes = Int(defaultDuration / 60)
        return "\(minutes)분"
    }
}

// MARK: - Focus 서브타입

enum FocusSubtype: String, CaseIterable, Codable {
    case production  = "만들기"
    case absorption  = "배우기"
    case training    = "연습"
    
    var icon: String {
        switch self {
        case .production: return "pencil.and.outline"
        case .absorption: return "book.pages"
        case .training:   return "arrow.triangle.2.circlepath"
        }
    }
}

// MARK: - Rest 서브타입

enum RestSubtype: String, CaseIterable, Codable {
    case cognitive  = "인지 충전"
    case emotional  = "정서 충전"
    
    var icon: String {
        switch self {
        case .cognitive: return "brain.head.profile"
        case .emotional: return "heart.text.square"
        }
    }
    
    var description: String {
        switch self {
        case .cognitive: return "몸과 뇌가 지쳤어요"
        case .emotional: return "마음이 지쳤어요"
        }
    }
}

// MARK: - 세션 상태

enum SessionStatus: String, Codable {
    case active      // 진행 중
    case completed   // 정상 완료
    case interrupted // 긴급 중단
}

// MARK: - 중단 트리거

enum InterruptTrigger: String, Codable {
    case shake
    case tripleTap
}

// MARK: - 감정 태그

enum EmotionTag: String, CaseIterable, Codable {
    case great    = "😊"
    case okay     = "😐"
    case sad      = "😔"
    case angry    = "😤"
    case anxious  = "😰"
    case grateful = "🤗"
}

// MARK: - 에너지 레벨 (1~5)

enum EnergyLevel: Int, Codable, CaseIterable {
    case exhausted = 1
    case tired     = 2
    case neutral   = 3
    case good      = 4
    case great     = 5
    
    var label: String {
        switch self {
        case .exhausted: return "완전 지침"
        case .tired:     return "피곤함"
        case .neutral:   return "보통"
        case .good:      return "좋음"
        case .great:     return "최고"
        }
    }
}
