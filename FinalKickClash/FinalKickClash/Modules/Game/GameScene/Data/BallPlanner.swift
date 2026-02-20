//  Created for FinalKickClash in 2026
//  BallPlanner.swift
//

import SpriteKit

final class BallPlanner {
    private let missZone: MissZone
    
    init(missZone: MissZone = .init()) {
        self.missZone = missZone
    }
    
    func plan(outcome: ShotOutcome, in scene: SKScene) -> BallFlightPlan? {
        let playableWidth = scene.size.width
        
        switch outcome {
            case .miss:
                let missPoint = makeMissPoint(in: scene)
                let spin = computeSpin(targetX: missPoint.x, sceneWidth: playableWidth)
                
                return BallFlightPlan(
                    target: .miss(point: missPoint),
                    duration: 0.95,
                    arcHeight: 90,
                    spin: spin,
                    vanishTailFraction: 0.28
                )
            case .goal(let n), .saved(let n):
                guard let p0 = worldPointForNumber(n) else { return nil }
                
                let jitter = CGPoint(
                    x: CGFloat.random(in: -10...10),
                    y: CGFloat.random(in: -6...6)
                )
                let p = CGPoint(x: p0.x + jitter.x, y: p0.y + jitter.y)
                let spin = computeSpin(targetX: p.x, sceneWidth: playableWidth)
                
                return BallFlightPlan(
                    target: .cell(number: n, point: p),
                    duration: 0.85,
                    arcHeight: 90,
                    spin: spin,
                    vanishTailFraction: 0
                )
        }
    }

    // MARK: - Spin
    private func computeSpin(targetX: CGFloat, sceneWidth: CGFloat) -> CGFloat {
        let dir: CGFloat
        if targetX == 0 {
            dir = Bool.random() ? 1 : -1
        } else {
            dir = targetX < 0 ? 1 : -1
        }
        let halfW = max(1, sceneWidth * 0.5)
        let t = min(1, abs(targetX) / halfW)
        let minTurns: CGFloat = 0.45
        let maxTurns: CGFloat = 2.4
        let shaped = pow(t, 1.1)
        let jitter: CGFloat = CGFloat.random(in: -0.1...0.1)
        let turns = max(0.3, (minTurns + (maxTurns - minTurns) * shaped) + jitter)
        return dir * turns * (.pi * 2)
    }

    private func worldPointForNumber(_ n: Int) -> CGPoint? {
        CellPositionProvider.shared.position(for: n)
    }
    
    private func makeMissPoint(in scene: SKScene) -> CGPoint {
        guard let gate = scene.childNode(withName: "//gateNode") else {
            return CGPoint(x: 0, y: scene.size.height / 2 + 200)
        }
        let gateLocal = gate.calculateAccumulatedFrame()

        let p1 = scene.convert(CGPoint(x: gateLocal.minX, y: gateLocal.minY), from: gate)
        let p2 = scene.convert(CGPoint(x: gateLocal.maxX, y: gateLocal.minY), from: gate)
        let p3 = scene.convert(CGPoint(x: gateLocal.minX, y: gateLocal.maxY), from: gate)
        let p4 = scene.convert(CGPoint(x: gateLocal.maxX, y: gateLocal.maxY), from: gate)

        let minX = min(p1.x, p2.x, p3.x, p4.x)
        let maxX = max(p1.x, p2.x, p3.x, p4.x)
        let minY = min(p1.y, p2.y, p3.y, p4.y)
        let maxY = max(p1.y, p2.y, p3.y, p4.y)

        let gateRect = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        let halfY = gateRect.midY

        let sideOutMin: CGFloat = 35
        let sideOutMax: CGFloat = 140

        let topOutMin: CGFloat = 25
        let topOutMax: CGFloat = 160

        let r = Double.random(in: 0..<1)

        if r < 0.45 {
            let x = gateRect.minX - CGFloat.random(in: sideOutMin...sideOutMax)
            let y = CGFloat.random(in: halfY...gateRect.maxY)
            return CGPoint(x: x, y: y)
        } else if r < 0.90 {
            let x = gateRect.maxX + CGFloat.random(in: sideOutMin...sideOutMax)
            let y = CGFloat.random(in: halfY...gateRect.maxY)
            return CGPoint(x: x, y: y)
        } else {
            let x = CGFloat.random(in: gateRect.minX...gateRect.maxX)
            let y = gateRect.maxY + CGFloat.random(in: topOutMin...topOutMax)
            return CGPoint(x: x, y: y)
        }
    }
}
