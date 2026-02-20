//  Created for FinalKickClash in 2026
//  TutorialSlideIntro.swift
//

import SpriteKit

final class TutorialSlideIntro: TutorialSlideNode {
    private var tapNode: TapHintNode!
    
    private let titleLabel = SKLabelNode(text: "Place your bet here")
    private let subtitleLabel = SKLabelNode(text: "Choose how much you want to bet \nbefore starting the round.")

    override init() {
        super.init()
        setupUI()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        titleLabel.fontName = GameConstants.Resources.fontName
        titleLabel.fontSize = 18
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: -180, y: 80)
        titleLabel.horizontalAlignmentMode = .left
        titleLabel.zPosition = 11

        subtitleLabel.numberOfLines = 2
        subtitleLabel.fontName = GameConstants.Resources.fontName
        subtitleLabel.fontSize = 14
        subtitleLabel.fontColor = .white
        subtitleLabel.position = CGPoint(x: -180, y: 20)
        subtitleLabel.horizontalAlignmentMode = .left
        subtitleLabel.zPosition = 11

        tapNode = .init(
            position: .init(x: -230, y: 60),
            angle: .pi / 0.55
        )
        addChild(titleLabel)
        addChild(subtitleLabel)
        addChild(tapNode)
        tapNode.start()
    }

    override func layout(in scene: SKScene) {
        super.layout(in: scene)
        position = .zero
    }
}

import SwiftUI
#Preview {
    GameView(viewModel: .init())
        .environmentObject(AppCoordinator())
}
