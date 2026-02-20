//  Created for FinalKickClash in 2026
//  RippleStyle.swift
//

import SpriteKit

struct RippleStyle: Hashable {
    let diameter: Int
    let ringCount: Int
    let baseScaleA: CGFloat
    let baseScaleB: CGFloat
    let duration: TimeInterval
    let blurRadius: CGFloat
}

enum RipplePresets {
    static let win = RippleStyle(
        diameter: 100,
        ringCount: 10,
        baseScaleA: 0.1,
        baseScaleB: 0.12,
        duration: 1.15,
        blurRadius: 2.5
    )

    static let lose = RippleStyle(
        diameter: 100,
        ringCount: 10,
        baseScaleA: 0.1,
        baseScaleB: 0.12,
        duration: 1.15,
        blurRadius: 2.5
    )
}

enum RippleAssets {
    static func preload() {
        preload(style: RipplePresets.win,  cacheKey: "win",  color: SKColor(red: 0.10, green: 0.95, blue: 0.35, alpha: 1.0))
        preload(style: RipplePresets.lose, cacheKey: "lose", color: SKColor(red: 0.98, green: 0.20, blue: 0.25, alpha: 1.0))
    }

    private static func preload(style: RippleStyle, cacheKey: String, color: SKColor) {
        _ = RippleTextureCache.shared.texture(diameter: style.diameter, ringCount: style.ringCount, cacheKey: cacheKey, color: color)
    }
}
