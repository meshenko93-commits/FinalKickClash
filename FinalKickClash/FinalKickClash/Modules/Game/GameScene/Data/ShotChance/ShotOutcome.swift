//  Created for FinalKickClash in 2026
//  ShotOutcome.swift
//

import SpriteKit

enum ShotOutcome: Equatable {
    case miss
    case saved(number: Int)
    case goal(number: Int)
    
    var resultColor: SKColor? {
        switch self {
            case .miss:  return nil
            case .saved: return .green
            case .goal:  return .red
        }
    }
}
