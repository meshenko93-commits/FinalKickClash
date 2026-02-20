//  Created for FinalKickClash in 2026
//  BallTarget.swift
//

import SpriteKit

struct BallFlightPlan {
    let target: BallTarget
    let duration: TimeInterval
    let arcHeight: CGFloat
    let spin: CGFloat
    let vanishTailFraction: Double
}

struct MissZone {
    var topExtra: ClosedRange<CGFloat> = 40...120
    var sideExtra: ClosedRange<CGFloat> = 40...120
    var pickTopChance: Double = 0.6
}

enum BallTarget {
    case miss(point: CGPoint)
    case cell(number: Int, point: CGPoint)
}
