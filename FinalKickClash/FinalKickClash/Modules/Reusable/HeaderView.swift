//HeaderView.swift

import SwiftUI
import Combine

//MARK: - HeaderViewModel
final class HeaderViewModel: ObservableObject {
    @Published var coinsCount: Int
    @Published var isSoundOn: Bool
    @Published var isMusicOn: Bool
    
    private let musicService = MusicManager.shared
    private let soundsService = SoundsManager.shared
    private let storage = StorageService.shared
    
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        self.isSoundOn = storage.soundsEnable
        self.isMusicOn = storage.musicEnable
        self.coinsCount = storage.coinsCount
        
        storage.events
            .receive(on: DispatchQueue.main)
            .filter({ $0 == .coinsCountUpdated })
            .sink { [weak self] _ in
                guard let self else { return }
                self.coinsCount = self.storage.coinsCount
            }
            .store(in: &cancellables)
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

//MARK: - HeaderView
struct HeaderView: View {
    @StateObject var viewModel: HeaderViewModel = .init()
        
    let type: HeaderType
    
    var onAction: ((HeaderAction) -> Void)? = nil
    
    var body: some View {
        content
            .overlay(alignment: .top) {
                titleView(for: type)
            }
    }
}

//MARK: - Content
extension HeaderView {
    @ViewBuilder
    private var content: some View {
        HStack(spacing: Design.value(20)) {
            switch type {
                case .main:
                    shareButton
                    Spacer()
                    settingsButton
                case .game:
                    pauseButton
                    Spacer()
                    infoButton
                case .rules, .shop:
                    Spacer()
                    backButton
                default:
                    EmptyView()
            }
        }
        .frame(width: Design.value(620), height: Design.value(40))
        .padding(.top, Design.value(20))
    }

    @ViewBuilder
    private func titleView(for type: HeaderType) -> some View {
        if let titleImage = type.titleImage {
            Image(.titleDialogBg)
                .resizable()
                .frame(width: Design.value(260), height: Design.value(50))
                .overlay {
                    Text(titleImage.uppercased())
                        .font(Design.daciaBlack(20))
                        .foregroundColor(.customBlue)
                }
        }
    }
    
    private var pauseButton: some View {
        ButtonTemplate(image: .btnNavPause, width: Design.value(40)) {
            onAction?(.pause)
        }
    }
    
    private var infoButton: some View {
        ButtonTemplate(image: .btnNavRules, width: Design.value(40)) {
            onAction?(.openInfo)
        }
    }
    
    private var shareButton: some View {
        ButtonTemplate(image: .btnNavShare, width: Design.value(40)) {
            onAction?(.share)
        }
    }
    
    private var settingsButton: some View {
        ButtonTemplate(image: .btnNavSettings, width: Design.value(40)) {
            onAction?(.openSettings)
        }
    }
    
    private var backButton: some View {
        ButtonTemplate(image: .btnNavClose, width: Design.value(40)) {
            onAction?(.back)
        }
    }
}

//MARK: - HeaderType
enum HeaderType {
    case main
    case welcome
    case settings
    case shop
    case game
    case pause
    case bet
    case rules
    case notEnoughCoins
    
    var titleImage: String? {
        switch self {
            case .main, .game: nil
            case .welcome: "welcome bonus"
            case .settings: "settings"
            case .shop: "store"
            case .pause: "pause"
            case .bet: "bet"
            case .rules: "rules"
            case .notEnoughCoins: "oops!"
        }
    }
}

//MARK: - HeaderAction
enum HeaderAction {
    case back
    case share
    case pause
    case openSettings
    case openInfo
}
