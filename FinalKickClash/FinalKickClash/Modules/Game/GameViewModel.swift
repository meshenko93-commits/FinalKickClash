//GameViewModel.swift

import SwiftUI
import Combine
import SpriteKit

//MARK: - GameViewModel
final class GameViewModel: ObservableObject {
    @Published private(set) var scene: GameScene?
    @Published private(set) var popupViewModel: PopupViewModel?
    
    @Published private(set) var sceneIsReady = false
    @Published private(set) var popupIsActive = false
    
    private var gameSceneViewModel: GameSceneModel!
    
    private let storage: StorageService = .shared
    private var cancellables: Set<AnyCancellable> = []
    
    init() {
        setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        subscribeToSceneModel()
    }
    
    private func handleSceneEvent(_ event: GameSceneEvents) {
        switch event {
            case .openBetPanel:
                openBets()
            case .openNotEnoughtCoinsPopup:
                openPopup(type: .notEnoughCoins)
            case .openLosePopup:
                openPopup(type: .gameOver)
            case .openWinPopup(coinsWon: let coinsWon):
                openPopup(type: .win(coins: coinsWon))
        }
    }
    
    private func handlePopupEvent(_ event: PopupEvents) {
        switch event {
            case .saveBet(let newBet):
                gameSceneViewModel.saveNewBet(newBet)
                closePopup()
            case .returnToGame:
                closePopup()
            case .closeTapped:
                scene?.resetToInitialState()
                closePopup()
            default:
                break
        }
    }
}

extension GameViewModel {
    func setupNewGame() {
        scene = nil
        sceneIsReady = false
        
        setupSceneModel()
        recreateScene()
        setupSubscriptions()
    }
    
    func pause() {
        openPopup(type: .pause)
    }
    
    func openInfo() {
        openPopup(type: .info)
    }
    
    func openBets() {
        let currentBet = gameSceneViewModel.selectedBet
        openPopup(type: .bet(currentBet: currentBet))
    }
    
    func returnToGame() {
        closePopup()
    }
}

// MARK: - Setup
private extension GameViewModel {
    private func openPopup(type: PopupType) {
        popupViewModel = .init(type: type)
        popupViewModel?.events
            .receive(on: DispatchQueue.main)
            .sink { [weak self] event in self?.handlePopupEvent(event) }
            .store(in: &cancellables)
        
        popupIsActive = true
        scene?.isPaused = true
    }
    
    private func closePopup() {
        popupViewModel = nil
        popupIsActive = false
        scene?.isPaused = false
    }
    
    private func restartRound() {
       setupNewGame()
    }
    
    private func setupSceneModel() {
        let newViewModel = GameSceneModel()
        self.gameSceneViewModel = newViewModel
    }
    
    private func recreateScene() {
        DispatchQueue.global(qos: .userInitiated).async {
            guard
                let url = Bundle.main.url(
                    forResource: GameConstants.Resources.gameSceneName,
                    withExtension: "sks"
                ),
                let data = try? Data(contentsOf: url),
                let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data)
            else {
                print("❌ Failed to load GameScene.sks")
                return
            }
            unarchiver.setClass(GameScene.self, forClassName: "SKScene")
            unarchiver.requiresSecureCoding = false
            defer { unarchiver.finishDecoding() }

            guard let scene = unarchiver.decodeObject(
                forKey: NSKeyedArchiveRootObjectKey
            ) as? GameScene else {
                print("❌ Failed to decode GameScene")
                return
            }
            scene.viewModel = self.gameSceneViewModel
            scene.scaleMode = .aspectFill

            Task { @MainActor in
                self.scene = scene
                try? await Task.sleep(nanoseconds: 300_000_000)
                withAnimation {
                    self.sceneIsReady = true
                }
            }
        }
    }
    
    private func subscribeToSceneModel() {
        guard let model = gameSceneViewModel else { return }
        
        model.events
            .receive(on: DispatchQueue.main)
            .sink { [weak self] event in
                self?.handleSceneEvent(event)
            }
            .store(in: &cancellables)
    }
}
