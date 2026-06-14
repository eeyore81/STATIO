//
//  ModeSelectorView.swift
//  STATIO
//
import SwiftUI

struct ModeSelectorView: View {
    let mode: CognitiveMode          // ← 외부에서 주입 (Focus or Rest)
    var onSelect: (CognitiveMode, Any?) -> Void
    var onDismiss: () -> Void
    
    @State private var selectedFocusSubtype: FocusSubtype = .production
    @State private var selectedRestSubtype: RestSubtype = .cognitive
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 20) {
                    // 핸들
                    Capsule()
                        .fill(Color.secondary.opacity(0.3))
                        .frame(width: 36, height: 5)
                        .padding(.top, 12)
                    
                    Text(mode == .focus ? "어떤 몰입인가요?" : "어떤 회복이 필요한가요?")
                        .font(.headline)
                    
                    if mode == .focus {
                        focusSubtypePicker
                    } else {
                        restSubtypePicker
                    }
                    
                    // 시작 버튼
                    Button {
                        let subtype: Any? = mode == .focus ? selectedFocusSubtype : selectedRestSubtype
                        onSelect(mode, subtype)
                    } label: {
                        HStack {
                            Image(systemName: mode.icon)
                            Text("\(mode.rawValue) 시작하기")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(ModeSkin(mode: mode).accentColor)
                        .foregroundStyle(mode == .focus ? .black : .white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(Color(.systemBackground))
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
        }
    }
    
    private var focusSubtypePicker: some View {
        VStack(spacing: 8) {
            ForEach(FocusSubtype.allCases, id: \.self) { subtype in
                Button {
                    selectedFocusSubtype = subtype
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: subtype.icon)
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(subtype.rawValue)
                                .fontWeight(.medium)
                            Text(focusSubtypeDescription(subtype))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if selectedFocusSubtype == subtype {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(ModeSkin(mode: .focus).accentColor)
                        }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(selectedFocusSubtype == subtype ?
                                  ModeSkin(mode: .focus).accentColor.opacity(0.08) :
                                  Color.secondary.opacity(0.04))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var restSubtypePicker: some View {
        VStack(spacing: 8) {
            ForEach(RestSubtype.allCases, id: \.self) { subtype in
                Button {
                    selectedRestSubtype = subtype
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: subtype.icon)
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(subtype.rawValue)
                                .fontWeight(.medium)
                            Text(subtype.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if selectedRestSubtype == subtype {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(ModeSkin(mode: .rest).accentColor)
                        }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(selectedRestSubtype == subtype ?
                                  ModeSkin(mode: .rest).accentColor.opacity(0.08) :
                                  Color.secondary.opacity(0.04))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private func focusSubtypeDescription(_ subtype: FocusSubtype) -> String {
        switch subtype {
        case .production: return "글쓰기, 코딩, 만들기"
        case .absorption: return "읽기, 공부, 감상하기"
        case .training:   return "악기, 운동, 반복 연습"
        }
    }
}
