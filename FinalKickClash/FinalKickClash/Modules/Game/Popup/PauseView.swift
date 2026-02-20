//  Created for FinalKickClash in 2026
//  PauseView.swift
//

import SwiftUI
import Combine

//MARK: - PauseViewModel
final class PauseViewModel: ObservableObject {
    @Published var coinsCount: Int
    
    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        coinsCount = storage.coinsCount
        setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        cancellables.insert(storage.events.sink { [weak self] event in
            switch event {
                case .coinsCountUpdated:
                    self?.coinsCount = self?.storage.coinsCount ?? 0
                default: break
            }
        })
    }
}

// MARK: - PauseView
struct PauseView: View {
    @StateObject private var viewModel: PauseViewModel = .init()
    
    var event: (PopupEvents) -> Void
    
    var body: some View {
        VStack(spacing: Design.value(40)) {
            Spacer()
            BalanceView(coins: $viewModel.coinsCount)
            buttonsView
            backButton
        }
        .padding(.bottom, Design.value(30))
    }
    
    private var buttonsView: some View {
        HStack(spacing: Design.value(30)) {
            ButtonView {
                event(.homeTapped)
            } view: {
                Image(.btnHomeDialog)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Design.value(100))
            }
            ButtonView {
                event(.storeTapped)
            } view: {
                Image(.btnStoreDialog)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Design.value(100))
            }
            ButtonView {
                event(.settingsTapped)
            } view: {
                Image(.btnSettingsDialog)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Design.value(100))
            }
        }
        .padding(.bottom, Design.value(20))
    }
    
    private var backButton: some View {
        MainBackButton(title: "continue") {
            event(.returnToGame)
        }
    }
}

#Preview {
    PauseView(event: { _ in })
}
