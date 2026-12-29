import SwiftUI

// MARK: - 按钮（对应 TTextBtn / WoodButton）
struct TTextBtn: View {
    let text: String
    var bg: Color
    var fg: Color = .white
    var radius: CGFloat = 0
    var fontSize: CGFloat = 14
    var weight: Font.Weight = .bold
    var borderW: CGFloat = 0
    var borderColor: Color = .clear
    var padH: CGFloat = 0
    var padV: CGFloat = 0
    var height: CGFloat? = nil
    var fillWidth: Bool = false
    var enabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: { if enabled { action() } }) {
            Text(text)
                .font(.system(size: fontSize, weight: weight))
                .foregroundColor(fg)
                .multilineTextAlignment(.center)
                .padding(.horizontal, padH)
                .padding(.vertical, padV)
                .frame(maxWidth: fillWidth ? .infinity : nil)
                .frame(minHeight: height, maxHeight: height)
                .background(bg)
                .overlay(RoundedRectangle(cornerRadius: radius).stroke(borderColor, lineWidth: borderW))
                .clipShape(RoundedRectangle(cornerRadius: radius))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}

// MARK: - 分隔线（TDividerLine）
struct TDividerLine: View {
    @EnvironmentObject var s: AppStore
    var body: some View {
        Rectangle()
            .fill(s.woodLightC.opacity(0.5))
            .frame(height: 1)
            .padding(.horizontal, 16)
    }
}

// MARK: - 输入框（TInput）
struct TInputField: View {
    @EnvironmentObject var s: AppStore
    let placeholder: String
    @Binding var text: String
    var height: CGFloat = 42
    var fontSize: CGFloat = 14
    var radius: CGFloat = 12
    var bg: Color? = nil
    var padH: CGFloat = 12
    var borderW: CGFloat? = nil
    var keyboard: UIKeyboardType = .default
    var secure: Bool = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius)
        Group {
            if secure {
                SecureField("", text: $text, prompt: Text(placeholder).foregroundColor(s.subC))
                    .font(.system(size: fontSize))
                    .foregroundColor(s.textC)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .padding(.horizontal, padH)
                    .frame(height: height)
            } else {
                TextField("", text: $text, prompt: Text(placeholder).foregroundColor(s.subC))
                    .font(.system(size: fontSize))
                    .foregroundColor(s.textC)
                    .keyboardType(keyboard)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .padding(.horizontal, padH)
                    .frame(height: height)
            }
        }
        .background(bg ?? s.cardC)
        .overlay(shape.stroke(s.woodLightC, lineWidth: borderW ?? (s.darkMode ? 1 : 2)))
        .clipShape(shape)
    }
}
// MARK: - 多行输入框（TArea）
struct TAreaField: View {
    @EnvironmentObject var s: AppStore
    let placeholder: String
    @Binding var text: String
    var height: CGFloat = 96
    var fontSize: CGFloat = 14
    var radius: CGFloat = 10
    var bg: Color? = nil

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .font(.system(size: fontSize))
                    .foregroundColor(s.subC)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
            }
            TextEditor(text: $text)
                .font(.system(size: fontSize))
                .foregroundColor(s.textC)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
        }
        .frame(height: height)
        .background(bg ?? s.cardC)
        .overlay(RoundedRectangle(cornerRadius: radius).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
        .clipShape(RoundedRectangle(cornerRadius: radius))
    }
}

// MARK: - 弹窗遮罩
struct ModalLayer<Content: View>: View {
    let onTapOutside: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            Color.black.opacity(0.533).ignoresSafeArea().onTapGesture { onTapOutside() }
            content()
        }
    }
}

// MARK: - 底部弹层（TBottomSheet）
struct BottomSheet<Content: View>: View {
    @EnvironmentObject var s: AppStore
    let onClose: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.533).ignoresSafeArea().onTapGesture { onClose() }
                content()
                    .padding(16)
                    .frame(width: geo.size.width, height: geo.size.height * 0.82, alignment: .top)
                    .background(s.darkMode ? s.glassColor(94, 0x0D1113) : s.cardC)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 18, topTrailingRadius: 18))
                    .overlay(
                        UnevenRoundedRectangle(topLeadingRadius: 18, topTrailingRadius: 18)
                            .stroke(s.darkMode ? Color.white.opacity(0.35) : s.woodC, lineWidth: s.darkMode ? 1 : 2)
                    )
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }
}

// MARK: - 通用小控件
struct ChipS: View {
    @EnvironmentObject var s: AppStore
    let text: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(selected ? .white : s.textC)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(selected ? s.greenC : s.cardC)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? s.accentC : s.woodLightC, lineWidth: s.darkMode ? 1 : 2))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

/// 顶栏大标题 + 副标题（HeaderS / 页头）
struct HeaderTitle: View {
    @EnvironmentObject var s: AppStore
    let title: String
    let sub: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 24, weight: .bold)).foregroundColor(s.textC)
            Text(sub).font(.system(size: 12)).foregroundColor(s.subC)
        }
    }
}

/// 空白占位（等宽弹性）
struct FlexSpacer: View {
    var body: some View { Spacer(minLength: 0) }
}

/// 按钮小胶囊（如 关闭/已开）
struct MiniPill: View {
    @EnvironmentObject var s: AppStore
    let text: String
    var bg: Color? = nil
    var fg: Color? = nil
    var fontSize: CGFloat = 12
    var padH: CGFloat = 10
    var padV: CGFloat = 5
    var radius: CGFloat = 8
    var action: (() -> Void)? = nil

    var body: some View {
        let label = Text(text)
            .font(.system(size: fontSize, weight: .bold))
            .foregroundColor(fg ?? s.woodC)
            .padding(.horizontal, padH)
            .padding(.vertical, padV)
            .background(bg ?? s.cardDarkC)
            .clipShape(RoundedRectangle(cornerRadius: radius))
        if let act = action {
            Button(action: act) { label }.buttonStyle(.plain)
        } else {
            label
        }
    }
}
