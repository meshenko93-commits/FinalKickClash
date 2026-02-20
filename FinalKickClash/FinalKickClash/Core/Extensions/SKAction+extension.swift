//SKAction+extension.swift

import SpriteKit
import SwiftUI

extension SKAction {
    static func soundAction(with soundName: SoundName) -> SKAction {
        @AppStorage("sounds_enable") var soundsEnable: Bool = true
        guard soundsEnable else { return SKAction.run {} }
        return SKAction.playSoundFileNamed(soundName.file, waitForCompletion: false)
    }
}

// MARK: - Arc move action
extension SKAction {
    static func arcMove(to end: CGPoint, duration: TimeInterval, arcHeight: CGFloat) -> SKAction {
        .customAction(withDuration: duration) { node, elapsed in
            guard duration > 0 else { return }
            let t = max(0, min(1, elapsed / CGFloat(duration)))

            let key = "arcStart"
            let start: CGPoint
            if let v = node.userData?[key] as? NSValue {
                start = v.cgPointValue
            } else {
                start = node.position
                if node.userData == nil { node.userData = NSMutableDictionary() }
                node.userData?[key] = NSValue(cgPoint: start)
            }
            let x = start.x + (end.x - start.x) * t
            let y = start.y + (end.y - start.y) * t
            let lift = 4 * arcHeight * t * (1 - t)

            node.position = CGPoint(x: x, y: y + lift)
        }
    }
}
