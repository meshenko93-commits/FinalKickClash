//  Created for FinalKickClash in 2026
//  ShotChances.swift
//

import Foundation

/// Абсолютные вероятности исхода удара (сумма = 1.0)
struct ShotChances {
    let miss: Double   // мимо ворот
    let save: Double   // вратарь отбил
    let goal: Double   // гол (попадание в сектор)

    init(miss: Double, save: Double, goal: Double) {
        let sum = miss + save + goal
        precondition(abs(sum - 1.0) < 1e-9, "ShotChances must sum to 1.0, got \(sum)")
        self.miss = miss
        self.save = save
        self.goal = goal
    }

    /// 25% мимо, 25% сейв, 50% гол
    static let classic = ShotChances(miss: 0.25, save: 0.25, goal: 0.50)
}
