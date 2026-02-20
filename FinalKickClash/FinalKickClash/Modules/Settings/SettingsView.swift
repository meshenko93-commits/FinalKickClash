//  Created for AstroPupRush in 2025
//  SettingsView.swift
//

import SwiftUI
import Combine

//MARK: - SettingsViewModel
final class SettingsViewModel: ObservableObject {
    @Published var isSoundOn: Bool
    @Published var isMusicOn: Bool
    
    private let musicService = MusicManager.shared
    private let soundsService = SoundsManager.shared
    private let storage: StorageService
    
    init(storage: StorageService = .shared) {
        self.storage = storage
        self.isSoundOn = storage.soundsEnable
        self.isMusicOn = storage.musicEnable
    }
    
    func toggleSound() {
        isSoundOn.toggle()
        soundsService.toggle()
    }
    
    func toggleMusic() {
        isMusicOn.toggle()
        musicService.toggle()
    }
}

//MARK: - SettingsView
struct SettingsView: View {
    @StateObject var viewModel: SettingsViewModel = .init()

    @EnvironmentObject private var coordinator: AppCoordinator
    
    var body: some View {
        backgroundView
            .overlay(contentView)
            .overlay(alignment: .top) { header }
            .transition(.fall(from: .top))
    }
}

extension SettingsView {
    private var backgroundView: some View {
        Image(.dialogOverlayBlue)
            .resizable()
            .ignoresSafeArea()
            .scaledToFill()
    }
    
    private var header: some View {
        HeaderView(type: .settings) { event in
            switch event {
                case .share: coordinator.openShare()
                default: break
            }
        }
    }
    
    private var contentView: some View {
        VStack(spacing: Design.value(40)) {
            Spacer()
            soundsView
            utilityButtonsView
        }
        .padding(.bottom, Design.value(30))
    }
    
    private var soundsView: some View {
        HStack(spacing: Design.value(30)) {
            soundButton
            musicButton
        }
        .padding(.bottom, Design.value(15))
    }

    private var soundButton: some View {
        ButtonTemplate(image: viewModel.isSoundOn ? .btnSoundOnDialog : .btnSoundOffDialog,
                       width: Design.value(100)) {
            viewModel.toggleSound()
        }
    }
        
    private var musicButton: some View {
        ButtonTemplate(image: viewModel.isMusicOn ? .btnMusicOnDialog : .btnMusicOffDialog,
                       width: Design.value(100)) {
            viewModel.toggleMusic()
        }
    }
    
    private var utilityButtonsView: some View {
        HStack(spacing: 60) {
            ButtonView {
                coordinator.openPrivacy()
            } view: {
                UnderlinedMultilineText(
                    lines: ["PRIVACY", "POLICY"],
                    alignment: .trailing
                )
            }
            MainBackButton(title: "ok") {
                coordinator.popToRootOverlay()
            }
            ButtonView {
                coordinator.openContact()
            } view: {
                UnderlinedMultilineText(
                    lines: ["CONTACT", "US"],
                    alignment: .leading
                )
            }
        }
    }
}

struct UnderlinedMultilineText: View {
    let lines: [String]

    var lineHeight: CGFloat = 1
    var lineOffset: CGFloat = -Design.value(2)
    var lineSpacing: CGFloat = -Design.value(2)

    var alignment: HorizontalAlignment = .leading
    var font: Font = Design.daciaRegular(12)
    var color: Color = .white

    var body: some View {
        VStack(alignment: alignment, spacing: lineSpacing) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                UnderlinedText(
                    text: line,
                    lineHeight: lineHeight,
                    lineOffset: lineOffset,
                    alignment: alignment,
                    font: font,
                    color: color
                )
            }
        }
    }
}

struct UnderlinedText: View {
    let text: String
    var lineHeight: CGFloat = 1
    var lineOffset: CGFloat = -Design.value(2)
    var alignment: HorizontalAlignment = .leading
    var font: Font = Design.daciaRegular(12)
    var color: Color = .white

    @State private var textWidth: CGFloat = 0

    var body: some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(text)
                .font(font)
                .foregroundColor(color)
                .readWidth { textWidth = $0 }

            Rectangle()
                .fill(color)
                .frame(width: textWidth, height: lineHeight)
                .offset(y: lineOffset)
        }
    }
}

private struct WidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

private extension View {
    func readWidth(_ onChange: @escaping (CGFloat) -> Void) -> some View {
        background(
            GeometryReader { geo in
                Color.clear.preference(key: WidthKey.self, value: geo.size.width)
            }
        )
        .onPreferenceChange(WidthKey.self, perform: onChange)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppCoordinator())
}
