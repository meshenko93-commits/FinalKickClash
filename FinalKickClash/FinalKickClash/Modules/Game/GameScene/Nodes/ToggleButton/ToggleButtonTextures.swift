//  Created for FinalKickClash in 2026
//  ToggleButtonTextures.swift
//

import SpriteKit

struct ToggleButtonTextures {
    let selectedEnabled: SKTexture
    let selectedDisabled: SKTexture

    func texture(isSelected: Bool) -> SKTexture {
        switch isSelected {
        case true:   return selectedEnabled
        case false:  return selectedDisabled
        }
    }
}
