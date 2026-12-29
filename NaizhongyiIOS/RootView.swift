import SwiftUI

struct RootView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        ZStack {
            s.bgC.ignoresSafeArea()
            if s.darkMode {
                GlassBackground()
            }
            VStack(spacing: 0) {
                Group {
                    if !s.loaded {
                        Text("正在载入题库…")
                            .font(.system(size: 16))
                            .foregroundColor(s.textC)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        switch s.tab {
                        case 0: LearnView()
                        case 1: ReviewView()
                        case 2: HerbView()
                        default: MineView()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                BottomBarView()
            }
            overlays
        }
    }

    private func pickEyeImage() {
        ImagePickerCoordinator.shared.onPick = { img in
            s.cropImage = img
            s.eyeBgTip = ""
        }
        ImagePickerCoordinator.shared.pick()
    }
}

extension RootView {
    @ViewBuilder
    var overlays: some View {
        ReviewDeckSheet()
        QuizDeckSheet()
        QuizSettingsSheet()
        QuizJumpOverlay()
        ExamCardOverlay()
        ExamConfirmOverlay()
        CompareQuizOverlay()
        EyeBgSheet(onPick: { pickEyeImage() })
        EyeDisplaySheet()
        EyeCropView()
        AvatarDialog()
        EditCardDialog()
    }
}

struct BottomBarView: View {
    @EnvironmentObject var s: AppStore
    private let labels = ["练习", "复习", "药典", "我的"]

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(s.darkMode ? Color.white.opacity(0.25) : s.barBorderC)
                .frame(height: s.darkMode ? 0.5 : 1.5)
            HStack(spacing: 8) {
                ForEach(0..<4, id: \.self) { i in
                    let sel = s.tab == i
                    let shape = RoundedRectangle(cornerRadius: 10)
                    Button {
                        s.tab = i
                        s.mineSub = 0
                        if i == 1 { s.duePos = 0; s.flipped = false }
                    } label: {
                        Text(labels[i])
                            .font(.system(size: 15, weight: sel ? .bold : .medium))
                            .kerning(2)
                            .foregroundColor(sel ? .white : (s.darkMode ? Color.white.opacity(0.78) : SV_CREAM_TXT))
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(sel ? (s.darkMode ? Color(hex: 0x26423A) : s.greenC) : Color.clear)
                            .overlay(
                                shape.stroke(
                                    sel ? (s.darkMode ? Color(hex: 0x8FB3A4) : Color(hex: 0x3B6627)) : Color.clear,
                                    lineWidth: sel ? (s.darkMode ? 1 : 2) : 0
                                )
                            )
                            .clipShape(shape)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .background(s.barC.ignoresSafeArea(edges: .bottom))
    }
}
