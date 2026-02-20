//  Created for FinalKickClash in 2026
//  TutorialSlideIntro 3.swift
//

import SpriteKit

final class TutorialSlideGoal: TutorialSlideNode {
    private let titleLabel = SKLabelNode(text: "Start the game")
    private let subtitleLabel = SKLabelNode(text: "Tap Start to launch the round and see the result.")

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
        titleLabel.position = CGPoint(x: 0, y: 125)
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.zPosition = 11

        subtitleLabel.numberOfLines = 2
        subtitleLabel.fontName = GameConstants.Resources.fontName
        subtitleLabel.fontSize = 14
        subtitleLabel.fontColor = .white
        subtitleLabel.position = CGPoint(x: 0, y: -70)
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.zPosition = 11

        let tapNode = TapHintNode(
            position: CGPoint(x: 215, y: -135),
            angle: .pi / 2 - 50,
            zPosition: 15,
            flippedY: true
        )
        tapNode.start()
        
        addChild(titleLabel)
        addChild(subtitleLabel)
        addChild(tapNode)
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
