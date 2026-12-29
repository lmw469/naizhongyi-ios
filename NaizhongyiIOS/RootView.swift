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
                    switch s.tab {
                    case 0: Text("练习").font(.system(size: 20)).foregroundColor(s.textC)
                    case 1: Text("复习").font(.system(size: 20)).foregroundColor(s.textC)
                    case 2: Text("药典").font(.system(size: 20)).foregroundColor(s.textC)
                    default: Text("我的").font(.system(size: 20)).foregroundColor(s.textC)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                BottomBarView()
            }
        }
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
                            .background(sel ? (s.darkMode ? Color(hex: 0x26423A) : s.greenC).ignoresSafeArea(edges: .bottom) : Color.clear)
                            .overlay(
                                shape.stroke(
                                    sel ? (s.darkMode ? Color(hex: 0x8FB3A4) : Color(hex: 0x3B6627)) : Color.clear,
                                    lineWidth: sel ? (s.darkMode ? 1 : 2) : 0
                                )
                            )
                            .clipShape(shape)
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
