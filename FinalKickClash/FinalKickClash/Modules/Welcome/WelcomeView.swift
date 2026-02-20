//  Created for FinalKickClash in 2026
//  WelcomeViewModel.swift
//

import SwiftUI
import Combine

//MARK: - WelcomeViewModel
final class WelcomeViewModel: ObservableObject {
    private let storage = StorageService.shared

    struct BallOption: Identifiable, Equatable {
        let id: Int
        let image: ImageResource
    }

    @Published var balls: [BallOption] = [
        .init(id: 1, image: .btnWelcomeBall1),
        .init(id: 2, image: .btnWelcomeBall2),
        .init(id: 3, image: .btnWelcomeBall3)
    ]
    @Published var selectedBallId: Int? = nil
    @Published var reward: Int? = nil
    @Published var isRevealed: Bool = false
    @Published var bonusPulse: Bool = false

    func chooseBall(_ ball: BallOption) {
        guard !isRevealed else { return }
        
        let prize = [1000, 2000, 3000].randomElement()!
        
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            selectedBallId = ball.id
        }
        Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(nanoseconds: 220_000_000)
            SoundsManager.shared.playSound(.hooray)
            
            withAnimation(.easeInOut(duration: 0.25)) {
                self.reward = prize
                self.isRevealed = true
                self.bonusPulse.toggle()
            }
            self.storage.ballNumber = ball.id
            self.storage.coinsCount += prize
        }
    }
}

struct WelcomeView: View {
    @StateObject var viewModel: WelcomeViewModel = .init()
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        BackgroundView()
            .overlay(contentView)
            .overlay(alignment: .top) { header }
            .transition(.fall(from: .top))
    }
}

extension WelcomeView {
    private var header: some View {
        HeaderView(type: .welcome)
    }
    
    private var contentView: some View {
        VStack(spacing: Design.value(30)) {
            Spacer()
            Text(viewModel.isRevealed
                 ? "Your bonus +\(viewModel.reward ?? 0) Coins!"
                 : "Choose your Welcome Bonus")
            .font(Design.daciaBlack(18))
            .foregroundStyle(.white)

            balls
            
            MainBackButton(title: "continue") {
                coordinator.popToRootOverlay()
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .opacity(viewModel.isRevealed ? 1 : 0)
        }
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(.bottom, Design.value(30))
    }
    
    var balls: some View {
        HStack(spacing: Design.value(60)) {
            ForEach(viewModel.balls) { ball in
                ButtonView {
                    viewModel.chooseBall(ball)
                } view: {
                    Image(ball.image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: Design.value(120), height: Design.value(120))
                        .scaleEffect(scale(for: ball))
                        .opacity(opacity(for: ball))
                        .shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 6)
                }
                .disabled(viewModel.isRevealed)
            }
        }
    }
    
    private func scale(for ball: WelcomeViewModel.BallOption) -> CGFloat {
        guard let selected = viewModel.selectedBallId else { return 1.0 }
        return selected == ball.id ? 1.12 : 0.92
    }
    
    private func opacity(for ball: WelcomeViewModel.BallOption) -> CGFloat {
        guard viewModel.isRevealed else { return 1.0 }
        return viewModel.selectedBallId == ball.id ? 1.0 : 0.25
    }
}
    

#Preview {
    WelcomeView()
        .environmentObject(AppCoordinator())
}
