//  Created for FinalKickClash in 2026
//  CellPositionProvider.swift
//

import SpriteKit

final class CellPositionProvider {
    static let shared = CellPositionProvider()

    private var positions: [Int: CGPoint] = [:]

    private init() {}

    func register(cell number: Int, worldPoint: CGPoint) {
        positions[number] = worldPoint
    }

    func position(for cell: Int) -> CGPoint? {
        positions[cell]
    }

    func reset() {
        positions.removeAll()
    }
}
