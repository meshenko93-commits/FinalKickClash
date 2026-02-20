//  Created for FinalKickClash in 2026
//  GoalkeeperNode.swift
//

import SpriteKit

// MARK: - GoalkeeperNode (simple tier model)
final class GoalkeeperNode: SKSpriteNode {
    struct Textures {
        let idle: SKTexture
        let stretch: SKTexture
        let dive: SKTexture
    }

    private let tex: Textures
    private var baselineY: CGFloat = 0

    init(textures: Textures) {
        self.tex = textures
        super.init(texture: textures.idle, color: .clear, size: textures.idle.size())
        anchorPoint = CGPoint(x: 0.5, y: 0)
        zPosition = 2
        isHidden = true
        alpha = 0
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: API (НЕ МЕНЯЕМ)
    func reset() {
        removeAllActions()
        texture = tex.idle
        zRotation = 0
        alpha = 0
        isHidden = true
    }

    func appear(at gateCenter: CGPoint, duration: TimeInterval, completion: (() -> Void)? = nil) {
        removeAllActions()
        texture = tex.idle
        zRotation = 0
        alpha = 0
        isHidden = false

        let y = gateCenter.y - size.height / 3
        baselineY = y
        position = CGPoint(x: gateCenter.x, y: y)

        let fade = SKAction.fadeAlpha(to: 1.0, duration: duration)
        fade.timingMode = .easeOut
        run(fade) { completion?() }
    }

    func disappear(duration: TimeInterval, completion: (() -> Void)? = nil) {
        removeAllActions()
        isHidden = false

        let fade = SKAction.fadeOut(withDuration: duration)
        fade.timingMode = .easeOut
        run(.sequence([fade, .hide()])) { completion?() }
    }

    // MARK: New play logic (cell is in outcome, target is passed)
    func play(
        outcome: ShotOutcome,
        gateRect: CGRect,
        completion: (() -> Void)? = nil
    ) {
        removeAllActions()
        isHidden = false
        alpha = 1.0

        let cfg = Config()

        if baselineY == 0 {
            baselineY = gateRect.midY - gateRect.height * 0.12
            position.y = baselineY
        }
        let inner = gateRect.insetBy(
            dx: gateRect.width * cfg.padXRatio,
            dy: gateRect.height * cfg.padYRatio
        )
        let plan = makePlan(
            outcome: outcome,
            innerGate: inner,
            cfg: cfg
        )
        runPlan(plan, completion: completion)
    }
}

// MARK: - Model
private extension GoalkeeperNode {
    enum State { case idle, stretch, dive }

    struct Plan {
        let state: State
        let endPoint: CGPoint
        let endRotation: CGFloat
        let duration: TimeInterval
    }

    struct Config {
        let padXRatio: CGFloat = 0.08
        let padYRatio: CGFloat = 0.10

        // dive: крайние
        let diveCells: Set<Int> = [19,13,7,1, 2,3,4,5,6, 12,18,24]

        // stretch
        let stretchCells: Set<Int> = [8,14,20, 11,17,23]

        // idle strafe
        let idleCells: Set<Int> = [9,15,21, 10,16,22]

        // motion
        let strafe: CGFloat = 0.55
        let maxStrafeXRatio: CGFloat = 0.22  // from innerGate.width
        let diveOvershootX: CGFloat = 6      // tiny extra toward target for “hands cover”
        let rotateBias: CGFloat = 0.12       // small deviation if you want (radians)

        // durations
        let duration: TimeInterval = 0.41

        // miss: choose random cell to reuse same behaviour logic
        let allCells: [Int] = Array(1...24)
        let columns: Int = 6
        let rows: Int = 4
    }

    func makePlan(
        outcome: ShotOutcome,
        innerGate: CGRect,
        cfg: Config
    ) -> Plan {
        func clamp(_ v: CGFloat, _ a: CGFloat, _ b: CGFloat) -> CGFloat { min(max(v, a), b) }
        func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }
        
        let effectiveCell: Int = {
            switch outcome {
                case .saved(let c): return c
                case .miss:         return cfg.allCells.randomElement() ?? 1
                case .goal(let c):  return pickOppositeCell(goalCell: c, cfg: cfg)
            }
        }()
        let target = CellPositionProvider.shared.position(for: effectiveCell) ?? .zero
        
        let state: State = {
            let c = effectiveCell
            if cfg.diveCells.contains(c) { return .dive }
            if cfg.stretchCells.contains(c) { return .stretch }
            if cfg.idleCells.contains(c) { return .idle }
            return .idle
        }()
        let maxStrafe = innerGate.width * cfg.maxStrafeXRatio
        let targetXClamped = clamp(target.x, innerGate.minX, innerGate.maxX)
        let dxToTarget = targetXClamped - position.x
        let limitedTargetX = position.x + clamp(dxToTarget, -maxStrafe, maxStrafe)
        
        var endX = lerp(position.x, limitedTargetX, cfg.strafe)
        endX = clamp(endX, innerGate.minX, innerGate.maxX)
        
        if state == .dive {
            let dir: CGFloat = (target.x >= position.x) ? 1 : -1
            endX = clamp(endX + dir * cfg.diveOvershootX, innerGate.minX, innerGate.maxX)
        }
        let endPoint = CGPoint(x: endX, y: baselineY)
        
        let endRotation: CGFloat = {
            guard state == .dive else { return 0 }
            let vx = target.x - endPoint.x
            let vy = target.y - endPoint.y
            let angle = atan2(vy, vx)
            let upAligned = angle - (.pi / 2)
            let bias: CGFloat = (vx >= 0) ? -cfg.rotateBias : cfg.rotateBias
            return upAligned + bias
        }()
        return Plan(state: state, endPoint: endPoint, endRotation: endRotation, duration: cfg.duration)
    }
    
    private func pickOppositeCell(goalCell: Int, cfg: Config) -> Int {
        let columns = cfg.columns
        let rows = cfg.rows

        guard goalCell >= 1, goalCell <= columns * rows else {
            return cfg.allCells.randomElement() ?? 1
        }
        let goalCol0 = (goalCell - 1) % columns
        let half = columns / 2
        let isLeftHalf = goalCol0 < half
        let shiftedCol0 = isLeftHalf ? (goalCol0 + half) : (goalCol0 - half)

        let minCol0: Int
        let maxCol0: Int

        if isLeftHalf {
            minCol0 = min(max(shiftedCol0, 0), columns - 1)
            maxCol0 = columns - 1
        } else {
            minCol0 = 0
            maxCol0 = min(max(shiftedCol0, 0), columns - 1)
        }
        let targetCols0 = Set(minCol0...maxCol0)
        let candidates = cfg.allCells.filter { cell in
            let col0 = (cell - 1) % columns
            return targetCols0.contains(col0)
        }
        return candidates.randomElement() ?? cfg.allCells.randomElement() ?? 1
    }
}

// MARK: - Animation
private extension GoalkeeperNode {
    func runPlan(_ plan: Plan, completion: (() -> Void)?) {
        let planTex: SKTexture
        
        switch plan.state {
        case .idle:    planTex = tex.idle
        case .stretch: planTex = tex.stretch
        case .dive:    planTex = tex.dive
        }
        if plan.state != .dive {
            xScale = (plan.endPoint.x >= position.x) ? abs(xScale) : -abs(xScale)
        }
        let wait = SKAction.wait(forDuration: 0.35)
        let setTex = SKAction.setTexture(planTex)
        let move = SKAction.move(to: plan.endPoint, duration: plan.duration)
        move.timingMode = .easeOut

        let waitCompletion = SKAction.wait(forDuration: 0.5)
        
        if plan.state == .dive {
            let rot = SKAction.rotate(toAngle: plan.endRotation, duration: plan.duration, shortestUnitArc: true)
            rot.timingMode = .easeOut
                        
            let rotGroup = SKAction.group([rot, setTex, move])
            let sequence = SKAction.sequence([wait, rotGroup, waitCompletion])
            
            run(sequence) { completion?() }
        } else {
            let sequence = SKAction.sequence([wait, move, setTex, waitCompletion])
            run(sequence) { completion?() }
        }
    }
}
