//  MainView.swift

import SwiftUI
import Combine

//MARK: - MainViewModel
final class MainViewModel: ObservableObject {
    @Published private var ball: Int
    @Published var coinsCount: Int

    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        coinsCount = storage.coinsCount
        ball = storage.ballNumber
        
        storage.events.sink { [weak self] in
            switch $0 {
                case .coinsCountUpdated:
                    self?.coinsCount = self?.storage.coinsCount ?? 0
                default: break
            }
        }
        .store(in: &cancellables)
    }
    
    var ballNumber: Int {
        guard (1...3).contains(storage.ballNumber) else { return 1 }
        return storage.ballNumber
    }
    
    func setBall(number: Int) {
        storage.ballNumber = number
        ball = number
    }
    
    func needWelcomeBonusReward() -> Bool {
        storage.ballNumber == 0
    }
}

//MARK: - MainView
struct MainView: View {
    @StateObject var viewModel: MainViewModel = .init()
    
    @EnvironmentObject private var coordinator: AppCoordinator
    
    var body: some View {
        NavigationView {
            BackgroundView()
                .overlay(contentView)
                .overlay(alignment: .top) { header }
                .overlay(pushLinks)
                .overlay(overlayStackView)
                .fullScreenCover(isPresented: modalBinding(.share), content: {
                    ActivityView(text: Links.appId.rawValue)
                })
                .fullScreenCover(isPresented: modalBinding(.contact), content: {
                    SafariWebView(url: .init(string: Links.contactUs.rawValue)!)
                })
                .fullScreenCover(isPresented: modalBinding(.privacy), content: {
                    SafariWebView(url: .init(string: Links.privacyPolicy.rawValue)!)
                })
                .animation(.default, value: coordinator.overlayStack)
                .ignoresSafeArea()
                .onAppear {
                    if viewModel.needWelcomeBonusReward() {
                        coordinator.openWelcome()
                    }
                }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private func modalBinding(_ route: AppCoordinator.ModalRoute) -> Binding<Bool> {
        Binding(
            get: { coordinator.modal == route },
            set: { if !$0 { coordinator.closeModal() } }
        )
    }
}

extension MainView {
    private var pushLinks: some View {
        NavigationLink(
            "",
            destination: GameView(),
            isActive: Binding(
                get: { coordinator.push == .game },
                set: { if !$0 { coordinator.closePush() } }
            )
        )
    }
    
    private var overlayStackView: some View {
        ForEach(Array(coordinator.overlayStack.enumerated()), id: \.element) { index, route in
            overlayView(for: route)
                .zIndex(Double(index + 1))
        }
    }
    
    @ViewBuilder
    private func overlayView(for route: AppCoordinator.OverlayRoute) -> some View {
        switch route {
            case .shop:     ShopView()
            case .settings: SettingsView()
            case .welcome:  WelcomeView()
        }
    }
}

//MARK: - Content
extension MainView {
    @ViewBuilder
    private var contentView: some View {
        ZStack {
            gateView
            playerView
            bottomView
        }
        .frame(width: Design.value(620))
    }
    
    private var header: some View {
        HeaderView(type: .main) { action in
            switch action {
                case .share:        coordinator.openShare()
                case .openSettings: coordinator.openSettings()
                default: break
            }
        }
    }
    
    private var gateView: some View {
        GateView(
            coinsCount: $viewModel.coinsCount,
            onStore: { coordinator.openShop() }
        )
        .padding(.top, Design.value(20))
        .frame(maxHeight: .infinity, alignment: .top)
    }
    
    private var playerView: some View {
        GoalkeeperIdleView()
            .frame(maxHeight: .infinity, alignment: .top)
    }
    
    private var bottomView: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: -10) {
                Image("btn_welcome_ball_\(viewModel.ballNumber)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Design.value(40))

                Image(.bottomBg)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Design.value(65))
            }
            ButtonView {
                coordinator.startGame()
            } view: {
                Image(.btnPlay)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Design.value(70))
                    .frame(width: Design.value(100), height: Design.value(100))
                    .contentShape(Rectangle())
            }
            .padding(.bottom, Design.value(10))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

}

private struct GoalkeeperIdleView: View {
    @State private var isAnimating = false

    var body: some View {
        Image(.objPlayerPosition1)
            .resizable()
            .scaledToFit()
            .frame(width: Design.value(170))
            .scaleEffect(isAnimating ? 1.02 : 0.99, anchor: .bottom)
            .animation(
                .easeInOut(duration: 0.9).repeatForever(autoreverses: true),
                value: isAnimating
            )
            .onAppear { isAnimating = true }
            .overlay(alignment: .bottom) {
                Image(.playerShadow)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Design.value(20))
                    .offset(y: 10)
            }
    }
}

struct GateView: View {
    @Binding var coinsCount: Int
    var onStore: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                storeButton
                Spacer()
                balance
            }
            gateView
        }
        .frame(width: Design.value(450))
    }
    
    private var gateView: some View {
        Image(.objGate)
            .resizable()
            .scaledToFit()
    }
    
    private var storeButton: some View {
        ButtonView {
            onStore()
        } view: {
            Image(.btnStore)
                .resizable()
                .scaledToFit()
                .frame(height: Design.value(40))
        }
    }
    
    private var balance: some View {
        Image(.balanceBg)
            .resizable()
            .scaledToFit()
            .frame(height: Design.value(40))
            .overlay(alignment: .trailing) {
                Text(coinsCount.formattedString)
                    .font(Design.daciaBlack(16))
                    .foregroundColor(.customBlue)
                    .frame(width: Design.value(80), alignment: .trailing)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .offset(x: Design.value(-13), y: 5)
            }
    }
}

#Preview {
    MainView()
        .environmentObject(AppCoordinator())
}
