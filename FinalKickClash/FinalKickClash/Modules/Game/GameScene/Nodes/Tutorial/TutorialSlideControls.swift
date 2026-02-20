//  Created for FinalKickClash in 2026
//  TutorialSlideControls.swift
//

import SpriteKit

// MARK: - TutorialSlideControls
final class TutorialSlideControls: TutorialSlideNode {
    private let titleLabel = SKLabelNode(text: "Make your selection")
    private let subtitleLabel = SKLabelNode(text: "Pick the numbers or options you think will win.")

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

        let tap1Node = TapHintNode(
            position: CGPoint(x: -250, y: -120),
            angle: -.pi / 2,
            flippedY: false
        )
        tap1Node.start()
        
        let tap2Node = TapHintNode(
            position: CGPoint(x: 250, y: -120),
            angle: -.pi / 2,
            flippedY: true
        )
        tap2Node.start()
        
        addChild(titleLabel)
        addChild(subtitleLabel)
        addChild(tap1Node)
        addChild(tap2Node)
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
