import SwiftUI
import UIKit

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

// 星露谷浅色主题色板（与鸿蒙/安卓一致）
let SV_BG = Color(hex: 0xE5D3B3)
let SV_CARD = Color(hex: 0xFAF0DC)
let SV_CARD_DARK = Color(hex: 0xEFDFC0)
let SV_WOOD = Color(hex: 0x6E4726)
let SV_WOOD_LIGHT = Color(hex: 0x9C6B3F)
let SV_WOOD_BAR = Color(hex: 0x57361B)
let SV_GREEN = Color(hex: 0x5C9442)
let SV_GOLD = Color(hex: 0xE09F3E)
let SV_RED = Color(hex: 0xC8523B)
let SV_TEXT = Color(hex: 0x3D2614)
let SV_SUB = Color(hex: 0x7A5B40)
let SV_CREAM_TXT = Color(hex: 0xE8D5B7)

let EBB_DAYS: [Double] = [0.0, 1.0, 2.0, 4.0, 7.0, 15.0, 30.0, 60.0]
let STAMPS: [(text: String, color: UInt32)] = [
    ("医", 0x5C9442), ("针", 0x6E4726), ("艾", 0xE09F3E),
    ("脉", 0xC8523B), ("渊", 0x4A6B82), ("岐", 0x8C5A3C)
]

let UPDATE_MANIFEST_URL = "https://gitee.com/limengweidawang/naizhongyi/raw/master/update.json"
let APP_VERSION_CODE = 12
let APP_VERSION_NAME = "2.1"

// 液态玻璃背景（深色护眼模式）
struct GlassBackground: View {
    @EnvironmentObject var s: AppStore
    @State private var drift: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            if let img = s.eyeBgImage {
                ZStack {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .clipped()
                    Color(red: 5.0 / 255.0, green: 6.0 / 255.0, blue: 7.0 / 255.0)
                        .opacity(Double(s.eyeOverlayPct) / 100.0)
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.086), location: 0.0),
                            .init(color: Color.white.opacity(0.0), location: 0.16),
                            .init(color: Color.black.opacity(0.0), location: 0.84),
                            .init(color: Color.black.opacity(0.25), location: 1.0)
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                    if s.eyeBgBrightness > 50 {
                        VStack(spacing: 0) {
                            Color(hex: 0x050607).opacity(0.25).frame(height: h * 0.18)
                            Spacer(minLength: 0)
                            Color(hex: 0x050607).opacity(0.25).frame(height: h * 0.14)
                        }
                    }
                }
                .frame(width: w, height: h)
            } else {
                ZStack {
                    LinearGradient(
                        stops: [
                            .init(color: Color(hex: 0x0E1513), location: 0.0),
                            .init(color: Color(hex: 0x080B0A), location: 0.45),
                            .init(color: Color(hex: 0x060808), location: 1.0)
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                    // 左上翡翠柔光
                    RadialGradient(colors: [Color(hex: 0x1C4534), Color(hex: 0x123327).opacity(0.6), Color(hex: 0x123327).opacity(0.0)],
                                   center: .center, startRadius: 0, endRadius: max(w * 0.92, h * 0.36) * 0.5)
                        .frame(width: w * 0.92, height: h * 0.36)
                        .offset(x: -(w * 0.24) + drift * w * 0.05, y: -(h * 0.13) + drift * h * 0.03)
                    // 右侧墨青柔光
                    RadialGradient(colors: [Color(hex: 0x123A40), Color(hex: 0x103338).opacity(0.6), Color(hex: 0x103338).opacity(0.0)],
                                   center: .center, startRadius: 0, endRadius: max(w * 0.78, h * 0.30) * 0.5)
                        .frame(width: w * 0.78, height: h * 0.30)
                        .offset(x: w * 0.52 - drift * w * 0.06, y: h * 0.34 + drift * h * 0.04)
                    // 左下深碧柔光
                    RadialGradient(colors: [Color(hex: 0x153A2D), Color(hex: 0x102820).opacity(0.53), Color(hex: 0x102820).opacity(0.0)],
                                   center: .center, startRadius: 0, endRadius: max(w * 0.74, h * 0.30) * 0.5)
                        .frame(width: w * 0.74, height: h * 0.30)
                        .offset(x: -(w * 0.18) + drift * w * 0.04, y: h * 0.72)
                    // 顶部玻璃高光
                    LinearGradient(colors: [Color.white.opacity(0.078), Color.white.opacity(0.0)], startPoint: .top, endPoint: .bottom)
                        .frame(height: h * 0.24)
                        .frame(maxHeight: .infinity, alignment: .top)
                    // 底部暗角
                    LinearGradient(colors: [Color.black.opacity(0.0), Color.black.opacity(0.4)], startPoint: .top, endPoint: .bottom)
                        .frame(height: h * 0.18)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
                .frame(width: w, height: h)
                .clipped()
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 16).repeatForever(autoreverses: true)) { drift = 1 }
        }
    }
}

// 玻璃卡片修饰符（深色液态玻璃；浅色星露谷卡纸）
extension View {
    func glassCard(_ s: AppStore, radius: CGFloat, lightBorderW: CGFloat = 2, lightBorder: Color? = nil) -> some View {
        modifier(GlassCardModifier(s: s, radius: radius, lightBorderW: lightBorderW, lightBorder: lightBorder, sub: false, modal: false))
    }
    func glassPanel(_ s: AppStore, radius: CGFloat, lightBorderW: CGFloat = 2, lightBorder: Color? = nil) -> some View {
        modifier(GlassCardModifier(s: s, radius: radius, lightBorderW: lightBorderW, lightBorder: lightBorder, sub: true, modal: false))
    }
    func modalGlass(_ s: AppStore, radius: CGFloat) -> some View {
        modifier(GlassCardModifier(s: s, radius: radius, lightBorderW: 2, lightBorder: s.woodC, sub: false, modal: true))
    }
}

struct GlassCardModifier: ViewModifier {
    let s: AppStore
    let radius: CGFloat
    let lightBorderW: CGFloat
    let lightBorder: Color?
    let sub: Bool
    let modal: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if s.darkMode {
            if modal {
                let base = s.glassColor(94, 0x0D1113)
                content
                    .background(
                        LinearGradient(
                            colors: [base.blended(with: .white, amount: 0.10), base.blended(with: .white, amount: 0.02), base.blended(with: .black, amount: 0.06)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(shape.stroke(
                        LinearGradient(colors: [Color.white.opacity(0.70), Color.white.opacity(0.28), Color.white.opacity(0.10)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    ))
                    .clipShape(shape)
                    .shadow(color: Color.black.opacity(0.55), radius: 16, x: 0, y: 10)
            } else if sub {
                let base = s.cardDarkC
                content
                    .background(
                        LinearGradient(
                            colors: [base.blended(with: .white, amount: 0.09), base.blended(with: .white, amount: 0.02), base.blended(with: .black, amount: 0.06)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(shape.stroke(
                        LinearGradient(colors: [Color.white.opacity(0.50), Color.white.opacity(0.18), Color.white.opacity(0.08)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    ))
                    .clipShape(shape)
            } else {
                let base = s.cardC
                content
                    .background(
                        LinearGradient(
                            colors: [base.blended(with: .white, amount: 0.12), base.blended(with: .white, amount: 0.025), base.blended(with: .black, amount: 0.08)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(shape.stroke(
                        LinearGradient(colors: [Color.white.opacity(0.65), Color.white.opacity(0.25), Color.white.opacity(0.08)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    ))
                    .clipShape(shape)
                    .shadow(color: Color.black.opacity(0.40), radius: 10, x: 0, y: 6)
            }
        } else {
            content
                .background(sub ? s.cardDarkC : s.cardC)
                .overlay(shape.stroke(modal ? s.woodC : (lightBorder ?? (sub ? s.woodLightC : s.woodC)), lineWidth: modal ? 2 : lightBorderW))
                .clipShape(shape)
        }
    }
}

extension Color {
    /// 简单混色（用于玻璃高光）；返回带相同 alpha 的混色结果。
    func blended(with other: Color, amount: Double) -> Color {
        let a = UIColor(self)
        let b = UIColor(other)
        var ar: CGFloat = 0, ag: CGFloat = 0, ab: CGFloat = 0, aa: CGFloat = 0
        var br: CGFloat = 0, bg: CGFloat = 0, bb: CGFloat = 0, ba: CGFloat = 0
        a.getRed(&ar, green: &ag, blue: &ab, alpha: &aa)
        b.getRed(&br, green: &bg, blue: &bb, alpha: &ba)
        let t = CGFloat(min(max(amount, 0), 1))
        return Color(.sRGB, red: Double(ar + (br - ar) * t), green: Double(ag + (bg - ag) * t), blue: Double(ab + (bb - ab) * t), opacity: Double(aa))
    }
}
