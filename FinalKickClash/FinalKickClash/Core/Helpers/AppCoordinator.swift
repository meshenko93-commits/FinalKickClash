//  Created for FinalKickClash in 2026
//  AppCoordinator.swift
//

import SwiftUI
import Combine

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var overlayStack: [OverlayRoute] = []
    @Published var modal: ModalRoute? = nil
    @Published var push: PushRoute? = nil

    enum OverlayRoute: Hashable { case shop, settings, welcome }
    enum ModalRoute: Hashable { case share, contact, privacy }
    enum PushRoute: Hashable { case game }
    
    private var isTransitioning = false
    private let transitionDuration: TimeInterval = 0.35
    
    private func lockTransitions() {
        isTransitioning = true
        DispatchQueue.main.asyncAfter(deadline: .now() + transitionDuration) { [weak self] in
            self?.isTransitioning = false
        }
    }

    func pushOverlay(_ route: OverlayRoute) {
        guard !isTransitioning else { return }
        guard !overlayStack.contains(route) else { return }
        lockTransitions()
        overlayStack.append(route)
    }

    func popOverlay() {
        guard !isTransitioning else { return }
        guard !overlayStack.isEmpty else { return }
        lockTransitions()
        _ = overlayStack.popLast()
    }

    func popToRootOverlay() {
        guard !isTransitioning else { return }
        guard !overlayStack.isEmpty else { return }
        lockTransitions()
        overlayStack.removeAll()
    }

    func startGame() {
        guard !isTransitioning else { return }
        lockTransitions()
        push = .game
    }

    func closeAll() {
        guard !isTransitioning else { return }
        lockTransitions()
        overlayStack.removeAll()
        push = nil
    }
    
    func closePush() {
        push = nil
    }
    
    func closeModal() {
        modal = nil
    }
    
    // Convenience
    func openShop()     { pushOverlay(.shop) }
    func openSettings() { pushOverlay(.settings) }
    func openWelcome()  { pushOverlay(.welcome) }
    func openShare()    { modal = .share }
    func openContact()  { modal = .contact }
    func openPrivacy()  { modal = .privacy }
}
