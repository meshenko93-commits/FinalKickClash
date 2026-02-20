//  Created for FinalKickClash in 2026
//  RippleTextureCache.swift
//


import SpriteKit
import UIKit

final class RippleTextureCache {
    static let shared = RippleTextureCache()
    private init() {}

    struct Key: Hashable {
        let diameter: Int
        let ringCount: Int
        let cacheKey: String
    }

    private var cache: [Key: SKTexture] = [:]

    func texture(diameter: Int, ringCount: Int, cacheKey: String, color: SKColor) -> SKTexture {
        let key = Key(diameter: diameter, ringCount: ringCount, cacheKey: cacheKey)
        if let t = cache[key] { return t }

        let t = RippleFactory.makeTexture(diameter: CGFloat(diameter), ringCount: ringCount, color: color)
        cache[key] = t
        return t
    }
}
