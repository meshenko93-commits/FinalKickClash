//  Created for FinalKickClash in 2026
//  BetsPanelNode.swift
//

import SpriteKit

// MARK: - BetsPanelNode
final class BetsPanelNode: SKNode {
    let topGrid = SKNode()
    let bottomBar = SKNode()

    private(set) var numberButtons: [Int: ToggleButtonNode] = [:]
    private(set) var betButtons: [BetTarget: ToggleButtonNode] = [:]

    func buildFixed(
        scene: SKScene,

        // Верхняя сетка
        gridCols: Int = 6,
        gridRows: Int = 4,
        cellSize: CGSize = CGSize(width: 56, height: 28),
        gridGap: CGFloat = 5,

        // Отступ между верхом и низом
        gapBetweenTopAndBottom: CGFloat = 70,

        // Низ
        bottomRowGap: CGFloat = 2,
        bottomInset: CGFloat = 35,

        row1ButtonSize: CGSize = CGSize(width: 78, height: 28),
        row2ButtonSize: CGSize = CGSize(width: 64.7, height: 28),

        makeNumberButton: (Int) -> ToggleButtonNode,
        makeBetButton: (BetTarget) -> ToggleButtonNode
    ) {
        removeAllChildren()
        topGrid.removeAllChildren()
        bottomBar.removeAllChildren()
        numberButtons.removeAll()
        betButtons.removeAll()

        addChild(topGrid)
        addChild(bottomBar)

        // ---------- НИЗ: конфиг рядов ----------
        let row1: [BetTarget] = [
            .sector(.first8),
            .sector(.second8),
            .sector(.third8),
            .sector(.oneToTwelve),
            .sector(.thirteenToTwentyFour)
        ]

        let row2: [BetTarget] = [
            .parity(.even),
            .result(.miss),
            .color(.green),
            .color(.red),
            .result(.save),
            .parity(.odd)
        ]

        // ---------- НИЗ: размеры ----------
        let row1Width = CGFloat(row1.count) * row1ButtonSize.width + CGFloat(row1.count - 1) * bottomRowGap
        let row2Width = CGFloat(row2.count) * row2ButtonSize.width + CGFloat(row2.count - 1) * bottomRowGap
        let bottomWidth = max(row1Width, row2Width)
        let bottomHeight = row2ButtonSize.height + bottomRowGap + row1ButtonSize.height
        let bottomMinY = -scene.size.height / 2 + bottomInset
        bottomBar.position = CGPoint(x: -bottomWidth / 2, y: bottomMinY)

        layoutRow(
            in: bottomBar,
            targets: row2,
            buttonSize: row2ButtonSize,
            gap: bottomRowGap,
            containerWidth: bottomWidth,
            y: 0,
            makeButton: makeBetButton
        )
        layoutRow(
            in: bottomBar,
            targets: row1,
            buttonSize: row1ButtonSize,
            gap: bottomRowGap,
            containerWidth: bottomWidth,
            y: row2ButtonSize.height + bottomRowGap,
            makeButton: makeBetButton
        )

        // ---------- ВЕРХ: сетка ----------
        let topWidth = CGFloat(gridCols) * cellSize.width + CGFloat(gridCols - 1) * gridGap
        let topMinX = -topWidth / 2
        let topMinY = bottomMinY + bottomHeight + gapBetweenTopAndBottom
        topGrid.position = CGPoint(x: topMinX, y: topMinY)

        var n = 1
        for row in stride(from: gridRows - 1, through: 0, by: -1) { 
            for col in 0..<gridCols {
                let btn = makeNumberButton(n)
                numberButtons[n] = btn

                btn.size = cellSize

                let x = CGFloat(col) * (cellSize.width + gridGap) + cellSize.width / 2
                let y = CGFloat(row) * (cellSize.height + gridGap) + cellSize.height / 2
                btn.position = CGPoint(x: x, y: y)

                topGrid.addChild(btn)
                
                let worldPoint = scene.convert(CGPoint.zero, from: btn)
                CellPositionProvider.shared.register(
                    cell: n,
                    worldPoint: worldPoint
                )
                n += 1
            }
        }
    }

    private func layoutRow(
        in container: SKNode,
        targets: [BetTarget],
        buttonSize: CGSize,
        gap: CGFloat,
        containerWidth: CGFloat,
        y: CGFloat,
        makeButton: (BetTarget) -> ToggleButtonNode
    ) {
        let rowWidth = CGFloat(targets.count) * buttonSize.width + CGFloat(targets.count - 1) * gap
        let startX = (containerWidth - rowWidth) / 2

        for (i, t) in targets.enumerated() {
            let btn = makeButton(t)
            betButtons[t] = btn

            btn.size = buttonSize

            let x = startX + CGFloat(i) * (buttonSize.width + gap) + buttonSize.width / 2
            let centerY = y + buttonSize.height / 2
            btn.position = CGPoint(x: x, y: centerY)

            container.addChild(btn)
        }
    }
}

extension BetsPanelNode {
    func setPanelEnabled(_ enabled: Bool, animated: Bool = false) {
        let bottomAlpha: CGFloat = enabled ? 1.0 : 0.2

        if animated {
            bottomBar.run(.fadeAlpha(to: bottomAlpha, duration: 0.15))
        } else {
            bottomBar.alpha = bottomAlpha
        }
        for btn in betButtons.values {
            btn.isButtonEnabled = enabled
        }
        for btn in numberButtons.values {
            btn.isButtonEnabled = enabled
        }
    }
}

extension BetsPanelNode {
    func bringAllToFront(z: CGFloat = 12) {
        topGrid.zPosition = z
        bottomBar.zPosition = z
    }

    func bringTopOnlyToFront(z: CGFloat = 12) {
        topGrid.zPosition = z
        bottomBar.zPosition = 0
    }

    func resetZPositions() {
        topGrid.zPosition = 0
        bottomBar.zPosition = 0
    }
}
