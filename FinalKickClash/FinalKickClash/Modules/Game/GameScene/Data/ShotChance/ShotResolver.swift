//  Created for FinalKickClash in 2026
//  ShotResolver.swift
//

import Foundation

struct ShotResolver {
    var chances: ShotChances
    var numbersRange: ClosedRange<Int> = 1...24

    init(chances: ShotChances = .classic, numbersRange: ClosedRange<Int> = 1...24) {
        self.chances = chances
        self.numbersRange = numbersRange
    }

    func resolve() -> ShotOutcome {
        let r = Double.random(in: 0..<1)

        let missCut = chances.miss
        let saveCut = missCut + chances.save

        if r < missCut {
            return .miss
        } else if r < saveCut {
            return .saved(number: Int.random(in: numbersRange))
        } else {
            return .goal(number: Int.random(in: numbersRange))
        }
    }
}
