//  Created for FinalKickClash in 2026
//  BallStreakNode.swift
//

import SpriteKit

final class BallStreakNode: SKSpriteNode {
    private var lastWorldPos: CGPoint?

    init(length: CGFloat = 140, thickness: CGFloat = 26) {
        let tex = BallStreakNode.makeStreakTexture()
        super.init(texture: tex, color: .white, size: CGSize(width: length, height: thickness))
        alpha = 0
        zPosition = 9
        blendMode = .add
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
    }

    required init?(coder: NSCoder) { fatalError() }

    func start(at worldPos: CGPoint) {
        lastWorldPos = worldPos
        alpha = 1.0
        isHidden = false
    }

    func stop() {
        lastWorldPos = nil
        run(.fadeOut(withDuration: 0.12)) { [weak self] in
            self?.isHidden = true
        }
    }

    func update(current worldPos: CGPoint) {
        guard let last = lastWorldPos else {
            lastWorldPos = worldPos
            position = worldPos
            return
        }
        let dx = worldPos.x - last.x
        let dy = worldPos.y - last.y
        let dist = hypot(dx, dy)

        if dist < 0.5 {
            position = worldPos
            return
        }
        position = CGPoint(x: (worldPos.x + last.x) * 0.5, y: (worldPos.y + last.y) * 0.5)
        zRotation = atan2(dy, dx)

        let base: CGFloat = 90
        let extra = min(dist * 10, 180)
        size.width = base + extra
        alpha = min(0.95, 0.35 + dist * 0.08)

        lastWorldPos = worldPos
    }

    private static func makeStreakTexture(size: CGSize = CGSize(width: 256, height: 64)) -> SKTexture {
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        defer { UIGraphicsEndImageContext() }

        guard let ctx = UIGraphicsGetCurrentContext() else { return SKTexture() }

        let colors = [
            UIColor.white.withAlphaComponent(0.0).cgColor,
            UIColor.white.withAlphaComponent(0.9).cgColor,
            UIColor.white.withAlphaComponent(0.0).cgColor
        ] as CFArray
        let locations: [CGFloat] = [0.0, 0.5, 1.0]
        let space = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: space, colors: colors, locations: locations)!

        ctx.drawLinearGradient(
            gradient,
            start: CGPoint(x: 0, y: size.height / 2),
            end: CGPoint(x: size.width, y: size.height / 2),
            options: []
        )
        let img = UIGraphicsGetImageFromCurrentImageContext()!
        return SKTexture(image: img)
    }
}
