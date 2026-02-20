//  Created for FinalKickClash in 2026
//  BetsSelectionModel.swift
//

import Foundation

// MARK: - BetsSelectionModel
final class BetsSelectionModel {
    private(set) var picks: Set<BetTarget> = []

    func isSelected(_ target: BetTarget) -> Bool {
        picks.contains(target)
    }

    func set(_ target: BetTarget, selected: Bool) {
        if selected {
            picks.insert(target)
        } else {
            picks.remove(target)
        }
    }

    func toggle(_ target: BetTarget) {
        set(target, selected: !isSelected(target))
    }

    func clear() {
        picks.removeAll()
    }
}
