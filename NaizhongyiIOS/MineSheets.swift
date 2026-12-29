import SwiftUI
import UIKit

// MARK: - 相册选图（UIImagePickerController 封装）
final class ImagePickerCoordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    static let shared = ImagePickerCoordinator()
    var onPick: ((UIImage) -> Void)?

    func pick() {
        DispatchQueue.main.async {
            guard let top = Self.topViewController() else { return }
            let picker = UIImagePickerController()
            picker.sourceType = .photoLibrary
            picker.delegate = self
            top.present(picker, animated: true)
        }
    }

    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let windows = scenes.flatMap { $0.windows }
        let window = windows.first { $0.isKeyWindow } ?? windows.first
        var top = window?.rootViewController
        while let p = top?.presentedViewController { top = p }
        return top
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        let img = info[.originalImage] as? UIImage
        picker.dismiss(animated: true) { [weak self] in
            if let img = img { self?.onPick?(img) }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

// MARK: - 护眼背景弹层
struct EyeBgSheet: View {
    @EnvironmentObject var s: AppStore
    var onPick: () -> Void

    var body: some View {
        if s.showEyeBgSheet {
            ModalLayer(onTapOutside: { s.showEyeBgSheet = false }) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("护眼背景").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                            Text(s.eyeBgHasCustom ? "已使用本地图片 · 仅护眼模式显示" : "默认黑色液态玻璃（仅护眼模式生效）")
                                .font(.system(size: 12))
                                .foregroundColor(s.subC)
                        }
                        Spacer(minLength: 0)
                        MiniPill(text: "关闭", bg: s.cardDarkC, fg: s.woodC, fontSize: 13, padH: 10, padV: 6, radius: 8) {
                            s.showEyeBgSheet = false
                        }
                    }
                    Text("从本地相册选择一张静态图片，只保存在本机，不上传到云端；视频/动态照片不能设为背景，选好后可裁剪取景。")
                        .font(.system(size: 13))
                        .foregroundColor(s.subC)
                        .lineSpacing(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    TTextBtn(text: "从本地选择图片", bg: s.greenC, fg: .white, radius: 12, fontSize: 14, padV: 12, fillWidth: true) {
                        onPick()
                    }
                    if s.eyeBgHasCustom {
                        TTextBtn(text: "恢复默认背景", bg: s.cardDarkC, fg: s.textC, radius: 12, fontSize: 14,
                                 borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padV: 12, fillWidth: true) {
                            try? FileManager.default.removeItem(at: s.eyeBgFileURL())
                            s.eyeBgPath = ""
                            s.eyeBgImage = nil
                            s.eyeBgTip = "已恢复默认黑色背景"
                            s.saveV10Settings()
                        }
                    }
                    if !s.eyeBgTip.isEmpty {
                        Text(s.eyeBgTip).font(.system(size: 12)).foregroundColor(s.subC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .modalGlass(s, radius: 16)
                .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - 护眼显示弹层
struct EyeDisplaySheet: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.showEyeDisplaySheet {
            let hasBg = s.eyeBgHasCustom
            let brightEnabled = hasBg && s.darkMode
            let glassEnabled = s.darkMode
            let panelBg: Color = s.darkMode ? Color(hex: 0x101214, alpha: 0.90) : SV_CARD
            let subBg: Color = s.darkMode ? Color(hex: 0x0C1013, alpha: 0.85) : SV_CARD_DARK
            ModalLayer(onTapOutside: { s.saveV10Settings(); s.showEyeDisplaySheet = false }) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("护眼显示").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                            Text("仅护眼模式生效").font(.system(size: 12)).foregroundColor(s.subC)
                        }
                        Spacer(minLength: 0)
                        TTextBtn(text: "关闭", bg: subBg, fg: s.darkMode ? Color(hex: 0xB6CCC2) : s.woodC, radius: 8, fontSize: 13, padH: 10, padV: 6) {
                            s.saveV10Settings()
                            s.showEyeDisplaySheet = false
                        }
                    }
                    Text("可调背景明暗与模块通透程度，浅色星露谷不受影响。")
                        .font(.system(size: 13))
                        .foregroundColor(s.subC)
                        .lineSpacing(4)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // 背景亮度
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("背景亮度").font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                            Spacer(minLength: 0)
                            Text("\(s.eyeBgBrightness)%").font(.system(size: 13, weight: .bold)).foregroundColor(s.subC)
                        }
                        let selCol: Color = hasBg ? (s.darkMode ? Color(hex: 0x8FB3A4) : SV_GREEN) : Color(hex: 0xFFFFFF, alpha: 0.18)
                        let trkCol: Color = s.darkMode ? Color(hex: 0xFFFFFF, alpha: 0.20) : Color(hex: 0xD8C39E)
                        let thumbCol: Color = hasBg ? (s.darkMode ? .white : SV_WOOD) : Color(hex: 0xFFFFFF, alpha: 0.55)
                        Slider(value: Binding(get: { Double(s.eyeBgBrightness) }, set: { v in
                            if brightEnabled { s.eyeBgBrightness = Int((v / 5).rounded() * 5) }
                        }), in: 0...100, step: 5, onEditingChanged: { editing in
                            if !editing && brightEnabled { s.saveV10Settings() }
                        })
                        .tint(selCol)
                        .disabled(!brightEnabled)
                        HStack {
                            Text("暗").font(.system(size: 12)).foregroundColor(s.subC)
                            Spacer(minLength: 0)
                            Text("亮").font(.system(size: 12)).foregroundColor(s.subC)
                        }
                        if !hasBg {
                            Text("先选择本地背景图后可调背景亮度").font(.system(size: 12)).foregroundColor(s.subC)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else if !s.darkMode {
                            Text("开启护眼模式后预览背景亮度").font(.system(size: 12)).foregroundColor(s.subC)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(subBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .opacity(brightEnabled ? 1 : 0.45)

                    // 模块不透明度
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("模块不透明度").font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                            Spacer(minLength: 0)
                            Text("\(s.eyeGlassOpacity)%").font(.system(size: 13, weight: .bold)).foregroundColor(s.subC)
                        }
                        let selCol: Color = s.darkMode ? Color(hex: 0x8FB3A4) : SV_GREEN
                        Slider(value: Binding(get: { Double(s.eyeGlassOpacity) }, set: { v in
                            if glassEnabled { s.eyeGlassOpacity = Int((v / 5).rounded() * 5) }
                        }), in: 30...100, step: 5, onEditingChanged: { editing in
                            if !editing && glassEnabled { s.saveV10Settings() }
                        })
                        .tint(selCol)
                        .disabled(!glassEnabled)
                        HStack {
                            Text("通透").font(.system(size: 12)).foregroundColor(s.subC)
                            Spacer(minLength: 0)
                            Text("更实").font(.system(size: 12)).foregroundColor(s.subC)
                        }
                        Text("越实越易读；过低时仍保留安全底").font(.system(size: 12)).foregroundColor(s.subC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if !s.darkMode {
                            Text("开启护眼模式后预览模块不透明度").font(.system(size: 12)).foregroundColor(s.subC)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(subBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .opacity(glassEnabled ? 1 : 0.45)

                    TTextBtn(text: "完成", bg: s.greenC, fg: .white, radius: 12, fontSize: 14, padV: 12, fillWidth: true) {
                        s.saveV10Settings()
                        s.showEyeDisplaySheet = false
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(panelBg)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(s.woodC, lineWidth: s.darkMode ? 1 : 2))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - 护眼背景裁剪（9:20 框，拖动/缩放）
struct EyeCropView: View {
    @EnvironmentObject var s: AppStore
    @State private var scale: CGFloat = 1
    @State private var offX: CGFloat = 0
    @State private var offY: CGFloat = 0
    @State private var startScale: CGFloat = 1
    @State private var startX: CGFloat = 0
    @State private var startY: CGFloat = 0
    @State private var frameW: CGFloat = 0
    @State private var frameH: CGFloat = 0

    var body: some View {
        if let bmp = s.cropImage {
            let imgW = max(bmp.size.width, 1)
            let imgH = max(bmp.size.height, 1)
            ZStack {
                Color(hex: 0x0B0E0D, alpha: 0.96).ignoresSafeArea()
                VStack(spacing: 12) {
                    Text("裁剪护眼背景")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: 0xF2F6F3))
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    Text("双指缩放 · 单指拖动调整位置 · 当前 " + String(format: "%.1f", scale) + "×")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: 0xD8E2D5))
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    GeometryReader { g in
                        let fitW = min(g.size.width, g.size.height * 9.0 / 20.0)
                        let fw = max(fitW, 1)
                        let fh = fw * 20.0 / 9.0
                        let cover = max(fw / imgW, fh / imgH)
                        let baseW = imgW * cover
                        let baseH = imgH * cover
                        let dispW = baseW * scale
                        let dispH = baseH * scale
                        ZStack {
                            Image(uiImage: bmp)
                                .resizable()
                                .frame(width: dispW, height: dispH)
                                .offset(x: offX, y: offY)
                        }
                        .frame(width: fw, height: fh)
                        .clipped()
                        .overlay(Rectangle().stroke(Color(hex: 0xEAF3ED), lineWidth: 1.5))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .gesture(
                            SimultaneousGesture(
                                MagnificationGesture()
                                    .onChanged { v in
                                        let ns = min(max(startScale * v, 1), 3)
                                        scale = ns
                                        let nmx = max(0, (baseW * ns - fw) / 2)
                                        let nmy = max(0, (baseH * ns - fh) / 2)
                                        offX = min(max(offX, -nmx), nmx)
                                        offY = min(max(offY, -nmy), nmy)
                                    }
                                    .onEnded { _ in startScale = scale },
                                DragGesture()
                                    .onChanged { v in
                                        let nmx = max(0, (baseW * scale - fw) / 2)
                                        let nmy = max(0, (baseH * scale - fh) / 2)
                                        offX = min(max(startX + v.translation.width, -nmx), nmx)
                                        offY = min(max(startY + v.translation.height, -nmy), nmy)
                                    }
                                    .onEnded { _ in startX = offX; startY = offY }
                            )
                        )
                        .onAppear {
                            frameW = fw
                            frameH = fh
                        }
                        .onChange(of: fw) { v in
                            frameW = v
                            frameH = v * 20.0 / 9.0
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // 辅助缩放按钮（双指不方便时可用；按取景框中心缩放，并同步手势基准避免跳变）
                    HStack(spacing: 10) {
                        TTextBtn(text: "－ 缩小", bg: Color(hex: 0x1B2A24, alpha: 0.8), fg: Color(hex: 0xF2F6F3), radius: 10, fontSize: 13,
                                 borderW: 1, borderColor: Color(hex: 0x8FB3A4), padV: 8, fillWidth: true) {
                            applyZoom(-0.2, imgW: imgW, imgH: imgH)
                        }
                        TTextBtn(text: "重置取景", bg: Color(hex: 0x1B2A24, alpha: 0.8), fg: Color(hex: 0xF2F6F3), radius: 10, fontSize: 13,
                                 borderW: 1, borderColor: Color(hex: 0x8FB3A4), padV: 8, fillWidth: true) {
                            scale = 1; offX = 0; offY = 0
                            startScale = 1; startX = 0; startY = 0
                        }
                        TTextBtn(text: "＋ 放大", bg: Color(hex: 0x1B2A24, alpha: 0.8), fg: Color(hex: 0xF2F6F3), radius: 10, fontSize: 13,
                                 borderW: 1, borderColor: Color(hex: 0x8FB3A4), padV: 8, fillWidth: true) {
                            applyZoom(0.2, imgW: imgW, imgH: imgH)
                        }
                    }

                    if !s.eyeBgTip.isEmpty {
                        Text(s.eyeBgTip)
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: 0xFFE9D6))
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center)
                    }
                    HStack(spacing: 10) {
                        TTextBtn(text: "取消", bg: Color(hex: 0x1B2A24, alpha: 0.8), fg: Color(hex: 0xF2F6F3), radius: 12, fontSize: 14,
                                 borderW: 1, borderColor: Color(hex: 0x8FB3A4), padV: 12, fillWidth: true) {
                            s.cropImage = nil
                            s.eyeBgTip = ""
                        }
                        TTextBtn(text: "重新选择", bg: Color(hex: 0x1B2A24, alpha: 0.8), fg: Color(hex: 0xF2F6F3), radius: 12, fontSize: 14,
                                 borderW: 1, borderColor: Color(hex: 0x8FB3A4), padV: 12, fillWidth: true) {
                            ImagePickerCoordinator.shared.onPick = { img in
                                s.cropImage = img
                                s.eyeBgTip = ""
                                scale = 1; offX = 0; offY = 0; startScale = 1; startX = 0; startY = 0
                            }
                            ImagePickerCoordinator.shared.pick()
                        }
                    }
                    TTextBtn(text: "完成", bg: Color(hex: 0x26423A), fg: .white, radius: 12, fontSize: 15, padV: 13, fillWidth: true) {
                        let ok = s.applyEyeCrop(image: bmp, frameW: frameW, frameH: frameH, scale: scale, offX: offX, offY: offY)
                        if !ok {
                            s.eyeBgTip = "裁剪保存失败，已保留原背景，请重试"
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 28)
            }
            .ignoresSafeArea()
        }
    }

    // 以取景框中心为锚点改变缩放；同时同步手势基准值，避免按钮后第一次拖动/捏合跳变
    private func applyZoom(_ delta: CGFloat, imgW: CGFloat, imgH: CGFloat) {
        let fw = max(frameW, 1)
        let fh = fw * 20.0 / 9.0
        let cover = max(fw / imgW, fh / imgH)
        let bw = imgW * cover
        let bh = imgH * cover
        let ns = min(max(scale + delta, 1), 3)
        let nmx = max(0, (bw * ns - fw) / 2)
        let nmy = max(0, (bh * ns - fh) / 2)
        scale = ns
        offX = min(max(offX, -nmx), nmx)
        offY = min(max(offY, -nmy), nmy)
        startScale = ns
        startX = offX
        startY = offY
    }
}

extension AppStore {
    func applyEyeCrop(image: UIImage, frameW: CGFloat, frameH: CGFloat, scale: CGFloat, offX: CGFloat, offY: CGFloat) -> Bool {
        // 取景框固定为 9:20（即使 frameH 还没被 onAppear/onChange 写入，也能按 frameW 推导出正确比例）
        if frameW <= 0 { return false }
        let fw = frameW
        let fh = fw * 20.0 / 9.0
        let pxW0 = image.size.width * image.scale
        let pxH0 = image.size.height * image.scale
        if pxW0 < 1 || pxH0 < 1 { return false }
        let fmt0 = UIGraphicsImageRendererFormat()
        fmt0.scale = 1
        let norm = UIGraphicsImageRenderer(size: CGSize(width: pxW0, height: pxH0), format: fmt0).image { _ in
            image.draw(in: CGRect(x: 0, y: 0, width: pxW0, height: pxH0))
        }
        guard let cg = norm.cgImage else { return false }
        let imgW = max(image.size.width, 1)
        let imgH = max(image.size.height, 1)
        let cover = max(fw / imgW, fh / imgH)
        let baseW = imgW * cover
        let baseH = imgH * cover
        let sc = min(max(scale, 1), 3)
        let dispW = baseW * sc
        let dispH = baseH * sc
        guard dispW > 0 && dispH > 0 else { return false }
        let fx0 = 0.5 + (-fw / 2 - offX) / dispW
        let fx1 = 0.5 + (fw / 2 - offX) / dispW
        let fy0 = 0.5 + (-fh / 2 - offY) / dispH
        let fy1 = 0.5 + (fh / 2 - offY) / dispH
        let sx = fx0 * CGFloat(cg.width)
        let sy = fy0 * CGFloat(cg.height)
        let sw = (fx1 - fx0) * CGFloat(cg.width)
        let sh = (fy1 - fy0) * CGFloat(cg.height)
        let rect = CGRect(x: sx, y: sy, width: sw, height: sh).integral
            .intersection(CGRect(x: 0, y: 0, width: CGFloat(cg.width), height: CGFloat(cg.height)))
        if rect.isEmpty || rect.width < 1 || rect.height < 1 { return false }
        guard let cropped = cg.cropping(to: rect) else { return false }
        let croppedImg = UIImage(cgImage: cropped)
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        let final = UIGraphicsImageRenderer(size: CGSize(width: 1080, height: 2400), format: fmt).image { _ in
            croppedImg.draw(in: CGRect(x: 0, y: 0, width: 1080, height: 2400))
        }
        guard let data = final.jpegData(compressionQuality: 0.9) else { return false }
        do {
            try data.write(to: eyeBgFileURL(), options: .atomic)
        } catch {
            return false
        }
        eyeBgImage = UIImage(contentsOfFile: eyeBgFileURL().path) ?? final
        eyeBgPath = "eye_bg.jpg"
        eyeBgTip = "已设置裁剪后的本地护眼背景，约165KB，仅护眼模式显示"
        cropImage = nil
        showEyeBgSheet = false
        eyeBgBrightness = min(max(eyeBgBrightness, 0), 100)
        saveV10Settings()
        return true
    }
}
// MARK: - 头像与昵称弹窗
struct AvatarDialog: View {
    @EnvironmentObject var s: AppStore
    @State private var pickerOpen = false

    var body: some View {
        if s.showAvatar {
            ModalLayer(onTapOutside: { s.showAvatar = false }) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("自定义头像与昵称").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 12) {
                        if let img = s.avatarImage {
                            Image(uiImage: img)
                                .resizable().scaledToFill()
                                .frame(width: 52, height: 52)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodC, lineWidth: s.darkMode ? 1 : 2))
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12).fill(Color(argb: s.avatarBgVal))
                                Text(s.avatarText).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                            }
                            .frame(width: 52, height: 52)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodC, lineWidth: s.darkMode ? 1 : 2))
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(s.nickEdit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? s.nickname : s.nickEdit)
                                .font(.system(size: 16, weight: .bold)).foregroundColor(s.textC)
                            Text("当前预览效果").font(.system(size: 12)).foregroundColor(s.subC)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(s.cardDarkC)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    TTextBtn(text: "从手机相册选择头像", bg: s.greenC, fg: .white, radius: 10, fontSize: 14,
                             borderW: 2, borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 42, fillWidth: true) {
                        ImagePickerCoordinator.shared.onPick = { img in
                            s.setAvatarPhoto(img)
                        }
                        ImagePickerCoordinator.shared.pick()
                    }
                    if !s.avatarTip.isEmpty {
                        Text(s.avatarTip).font(.system(size: 12)).foregroundColor(s.woodC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Text("或选择印章头像").font(.system(size: 12, weight: .bold)).foregroundColor(s.subC)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 8) {
                        ForEach(Array(STAMPS.enumerated()), id: \.offset) { (_, st) in
                            let selected = s.avatarUri.isEmpty && s.avatarText == st.text
                            Button {
                                s.avatarText = st.text
                                s.avatarBgVal = Int64(0xFF000000) | Int64(st.color)
                                s.avatarUri = ""
                                s.avatarImage = nil
                                s.avatarImgB64 = ""
                                s.avatarTip = ""
                                s.saveProfile()
                            } label: {
                                Text(st.text)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .aspectRatio(1, contentMode: .fit)
                                    .background(Color(hex: st.color))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? (s.darkMode ? Color(hex: 0x8FB3A4) : SV_GOLD) : s.woodC, lineWidth: selected ? 3 : 2))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    TInputField(placeholder: "输入昵称", text: Binding(get: { s.nickEdit }, set: { s.nickEdit = $0 }),
                                height: 42, fontSize: 14, radius: 10, bg: s.cardDarkC, borderW: s.darkMode ? 1 : 1.5)
                    HStack(spacing: 12) {
                        TTextBtn(text: "取消", bg: s.cardDarkC, fg: s.textC, radius: 10, fontSize: 14, weight: .regular,
                                 borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, height: 42, fillWidth: true) {
                            s.showAvatar = false
                        }
                        TTextBtn(text: "完成", bg: s.greenC, fg: .white, radius: 10, fontSize: 14, weight: .regular,
                                 borderW: 1.5, borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 42, fillWidth: true) {
                            let v = s.nickEdit.trimmingCharacters(in: .whitespacesAndNewlines)
                            s.nickname = v.isEmpty ? "鹈鹕镇医学生" : v
                            s.saveProfile()
                            s.showAvatar = false
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .modalGlass(s, radius: 16)
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - 编辑卡片弹窗
struct EditCardDialog: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if !s.editId.isEmpty {
            ModalLayer(onTapOutside: { s.editId = "" }) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("编辑卡片").font(.system(size: 17, weight: .bold)).foregroundColor(s.textC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HStack(spacing: 8) {
                            TInputField(placeholder: "经脉", text: Binding(get: { s.editDeck }, set: { s.editDeck = $0 }),
                                        height: 38, fontSize: 13, radius: 8, bg: s.cardDarkC, borderW: s.darkMode ? 1 : 1.5)
                            TInputField(placeholder: "标签", text: Binding(get: { s.editTag }, set: { s.editTag = $0 }),
                                        height: 38, fontSize: 13, radius: 8, bg: s.cardDarkC, borderW: s.darkMode ? 1 : 1.5)
                        }
                        HStack {
                            Text("重点穴位").font(.system(size: 13)).foregroundColor(s.textC)
                            Spacer(minLength: 0)
                            TTextBtn(text: s.editKey ? "已标记" : "普通",
                                     bg: s.editKey ? s.darkGreenC : s.cardDarkC,
                                     fg: s.editKey ? .white : s.textC, radius: 8, fontSize: 12, padH: 10, padV: 4) {
                                s.editKey.toggle()
                            }
                        }
                        TAreaField(placeholder: "问题", text: Binding(get: { s.editQ }, set: { s.editQ = $0 }),
                                   height: 64, fontSize: 13, radius: 8, bg: s.cardDarkC)
                        TAreaField(placeholder: "答案", text: Binding(get: { s.editA }, set: { s.editA = $0 }),
                                   height: 92, fontSize: 13, radius: 8, bg: s.cardDarkC)
                        TInputField(placeholder: "刺法/禁忌（选填）", text: Binding(get: { s.editN }, set: { s.editN = $0 }),
                                    height: 38, fontSize: 13, radius: 8, bg: s.cardDarkC, borderW: s.darkMode ? 1 : 1.5)
                        HStack(spacing: 10) {
                            TTextBtn(text: "取消", bg: s.cardDarkC, fg: s.textC, radius: 10, fontSize: 14, weight: .regular,
                                     borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, height: 40, fillWidth: true) {
                                s.editId = ""
                            }
                            TTextBtn(text: "保存", bg: s.greenC, fg: .white, radius: 10, fontSize: 14, weight: .regular,
                                     borderW: 1.5, borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 40, fillWidth: true) {
                                s.cards = s.cards.map { c in
                                    if c.id == s.editId {
                                        return Card(id: c.id, deck: s.editDeck, tag: s.editTag, question: s.editQ, answer: s.editA, needling: s.editN, isKey: s.editKey, level: c.level, next: c.next)
                                    }
                                    return c
                                }
                                s.persistCards()
                                s.editId = ""
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 700)
                .modalGlass(s, radius: 16)
                .padding(.horizontal, 24)
            }
        }
    }
}
