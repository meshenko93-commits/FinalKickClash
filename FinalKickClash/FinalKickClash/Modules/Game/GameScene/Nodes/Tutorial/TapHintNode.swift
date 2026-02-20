//  Created for FinalKickClash in 2026
//  TapHintNode.swift
//

import SpriteKit

final class TapHintNode: SKSpriteNode {
    struct Config {
        let scaleFrom: CGFloat
        let scaleTo: CGFloat
        let tapDuration: TimeInterval
        let pauseDuration: TimeInterval

        static let `default` = Config(
            scaleFrom: 1.0,
            scaleTo: 0.85,
            tapDuration: 0.35,
            pauseDuration: 0.8
        )
    }

    private let config: Config
    private let animationKey = "tapAnimation"
    private let baseYSign: CGFloat

    init(
        position: CGPoint,
        angle: CGFloat,
        zPosition: CGFloat = 11,
        flippedY: Bool = false,
        config: Config = .default
    ) {
        self.config = config
        self.baseYSign = flippedY ? -1 : 1

        let texture = SKTexture(image: .icTap)
        super.init(texture: texture, color: .clear, size: texture.size())

        self.position = position
        self.zRotation = angle
        self.zPosition = zPosition

        // стартовый scale
        self.xScale = config.scaleFrom
        self.yScale = config.scaleFrom * baseYSign
    }

    required init?(coder: NSCoder) { fatalError() }

    func start() {
        guard action(forKey: animationKey) == nil else { return }

        // не setScale — ставим отдельно, чтобы сохранить знак
        xScale = config.scaleFrom
        yScale = config.scaleFrom * baseYSign

        let tapIn = SKAction.group([
            .scaleX(to: config.scaleTo, duration: config.tapDuration),
            .scaleY(to: config.scaleTo * baseYSign, duration: config.tapDuration)
        ])
        tapIn.timingMode = .easeOut

        let tapOut = SKAction.group([
            .scaleX(to: config.scaleFrom, duration: config.tapDuration),
            .scaleY(to: config.scaleFrom * baseYSign, duration: config.tapDuration)
        ])
        tapOut.timingMode = .easeIn

        let pause = SKAction.wait(forDuration: config.pauseDuration)

        run(.repeatForever(.sequence([tapIn, tapOut, pause])), withKey: animationKey)
    }

    func stop() {
        removeAction(forKey: animationKey)
        xScale = config.scaleFrom
        yScale = config.scaleFrom * baseYSign
    }
}
