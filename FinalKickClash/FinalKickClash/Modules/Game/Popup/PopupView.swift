//  Created for FinalKickClash in 2026
//  ViewModel.swift
//

import SwiftUI
import Combine

//MARK: - PopupViewModel
final class PopupViewModel: ObservableObject {
    @Published private(set) var type: PopupType
    @Published private(set) var headerType: HeaderType?
    
    private(set) var events: PassthroughSubject<PopupEvents, Never> = .init()
    
    init(type: PopupType) {
        self.type = type
        self.headerType = type.headerType
    }
    
    func onReturnTapped()            { events.send(.returnToGame) }
    func onCloseTapped()             { events.send(.closeTapped) }
    func onHomeTapped()              { events.send(.homeTapped) }
    func onStoreTapped()             { events.send(.storeTapped) }
    func onSettingsTapped()          { events.send(.settingsTapped) }
    func onSaveBetTapped(_ bet: Bet) { events.send(.saveBet(newBet: bet)) }
}

// MARK: - PopupView
struct PopupView: View {
    @ObservedObject var viewModel: PopupViewModel
    
    var body: some View {
        backgroundView
            .overlay(content)
            .overlay(alignment: .top) { header }
            .transition(.fall(from: .top))
    }
}

extension PopupView {
    private var backgroundView: some View {
        Image(viewModel.type.backgroundImage)
            .resizable()
            .ignoresSafeArea()
            .scaledToFill()
    }
    
    @ViewBuilder
    private var header: some View {
        if let headerType = viewModel.headerType {
            HeaderView(type: headerType) { event in
                switch event {
                    case .back: viewModel.onReturnTapped()
                    default:    break
                }
            }
        }
    }
    
    @ViewBuilder
    private var content: some View {
        HStack {
            switch viewModel.type {
                case .pause:
                    pauseView
                case .info:
                    RulesScrollView()
                case .bet(let currentBet):
                    betView(currentBet)
                case .notEnoughCoins:
                    noCoinsView
                case .win(let coins):
                    resultView(.win(coins))
                case .gameOver:
                    resultView(.lose)
            }
        }
        .frame(width: Design.value(620))
    }
    
    private var pauseView: some View {
        PauseView() { event in
            switch event {
                case .homeTapped:     viewModel.onHomeTapped()
                case .storeTapped:    viewModel.onStoreTapped()
                case .settingsTapped: viewModel.onSettingsTapped()
                case .returnToGame:   viewModel.onReturnTapped()
                default:              break
            }
        }
    }
    
    private func betView(_ bet: Bet) -> some View {
        BetControlView(bet: bet) { newBet in
            viewModel.onSaveBetTapped(newBet)
        }
    }
    
    private func resultView(_ result: BetResult) -> some View {
        ResultView(roundResult: result) {
            viewModel.onCloseTapped()
        }
    }
    
    private var noCoinsView: some View {
        NoCoinsView() { event in
            switch event {
                case .returnToGame: viewModel.onReturnTapped()
                case .storeTapped:  viewModel.onStoreTapped()
                default:            break
            }
        }
    }
}

enum PopupType: Equatable {
    case pause
    case gameOver
    case notEnoughCoins
    case info
    case bet(currentBet: Bet)
    case win(coins: Int)
    
    var headerType: HeaderType? {
        switch self {
            case .pause:
                return .pause
            case .info:
                return .rules
            case .bet:
                return .bet
            case .notEnoughCoins:
                return .notEnoughCoins
            default:
                return nil
        }
    }
    
    var backgroundImage: ImageResource {
        switch self {
            case .notEnoughCoins:
                return .dialogOverlayRed
            case .gameOver:
                return .dialogOverlayLose
            case .win:
                return .dialogOverlayGoal
            default:
                return .dialogOverlayBlue
        }
    }
}

// MARK: - PopupEvents
enum PopupEvents {
    case homeTapped
    case storeTapped
    case settingsTapped
    case saveBet(newBet: Bet)
    case returnToGame
    case closeTapped
}

#Preview {
    PopupView(viewModel: .init(type: .gameOver))
}
