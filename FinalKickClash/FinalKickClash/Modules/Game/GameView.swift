//GameView.swift

import SwiftUI
import SpriteKit
import Combine

//MARK: - GameView
struct GameView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    
    @StateObject var viewModel: GameViewModel = .init()
    
    var body: some View {
        BackgroundView()
            .overlay {
                if let scene = viewModel.scene {
                    SpriteView(scene: scene, options: [.allowsTransparency])
                }
            }
            .overlay(alignment: .top) { header }
            .overlay(popupView)
            .overlay(overlayStackView)
            .overlay {
                if !viewModel.sceneIsReady {
                    loadingView
                }
            }
            .animation(.default, value: coordinator.overlayStack)
            .ignoresSafeArea()
            .navigationBarHidden(true)
            .onAppear {
                viewModel.setupNewGame()
            }
    }

}

//MARK: - Content
extension GameView {
    private var header: some View {
        HeaderView(type: .game) { event in
            switch event {
                case .pause:    viewModel.pause()
                case .openInfo: viewModel.openInfo()
                case .back:     viewModel.returnToGame()
                default: break
            }
        }
    }
    
    @ViewBuilder
    private var popupView: some View {
        Group {
            if let popupViewModel = viewModel.popupViewModel, viewModel.popupIsActive {
                PopupView(viewModel: popupViewModel)
                    .onReceive(popupViewModel.events) { event in
                        switch event {
                            case .homeTapped:
                                coordinator.closeAll()
                            case .storeTapped:
                                coordinator.openShop()
                            case .settingsTapped:
                                coordinator.openSettings()
                            default:
                                break
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .animation(.default, value: viewModel.popupIsActive)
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
    
    private var loadingView: some View {
        BackgroundView()
            .overlay{
//                Image(.)
//                    .resizable()
//                    .aspectRatio(contentMode: .fit)
            }
            .overlay( Color.black.opacity(0.5) )
            .overlay(
                ProgressView("")
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            )
            .ignoresSafeArea()
    }
}

#Preview {
    GameView(viewModel: .init())
        .environmentObject(AppCoordinator())
}
