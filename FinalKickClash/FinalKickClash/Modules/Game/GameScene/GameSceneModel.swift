//GameSceneModel.swift

import Foundation
import SwiftUI
import Combine

//MARK: - GameSceneModel
class GameSceneModel {
    var events: PassthroughSubject<GameSceneEvents, Never> = .init()
    private var cancellables: Set<AnyCancellable> = .init()
    
    ///Game constants
    private let storage: StorageService = .shared

    
    ///Game variable
    var ballImage: String {
        "ball_" + storage.ballNumber.formattedString
    }
    var isFirstEntry: Bool { storage.firstEntry }
    
    ///Published variable
    @Published private(set) var selectedBet: Bet = .v10
    @Published private(set) var coinsCount: Int


    
    init() {
        coinsCount = storage.coinsCount
        setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        storage.events
            .sink { [weak self] in
                guard let self = self else { return }
                switch $0 {
                    case .coinsCountUpdated:
                        self.coinsCount = self.storage.coinsCount
                    default:
                        break
                }
            }
            .store(in: &cancellables)
    }
}

//MARK: - GameSceneModel Public Action
extension GameSceneModel {
    func saveNewBet(_ bet: Bet) {
        selectedBet = bet
    }
    
    func makeBet(picksSum: Int) {
        storage.coinsCount -= picksSum
    }
    
    func openBetPanel() {
        events.send(.openBetPanel)
    }
    
    func win(with coins: Int) {
        storage.coinsCount += coins
        events.send(.openWinPopup(coinsWon: coins))
    }
    
    func lose() {
        events.send(.openLosePopup)
    }
    
    func notEnoughtCoins() {
        events.send(.openNotEnoughtCoinsPopup)
    }
    
    func tutorialDone() {
        storage.firstEntry = false
    }
}

//MARK: - Calculacions and other methods
extension GameSceneModel {

}

//MARK: - GameSceneEvents
enum GameSceneEvents {
    case openBetPanel
    case openNotEnoughtCoinsPopup
    case openLosePopup
    case openWinPopup(coinsWon: Int)
}
