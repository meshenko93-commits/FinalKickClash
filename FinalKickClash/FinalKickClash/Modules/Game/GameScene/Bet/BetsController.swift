//  Created for FinalKickClash in 2026
//  BetsController.swift
//

import SpriteKit

// MARK: - BetsController
final class BetsController {
    struct Output {
        var onSelectionChanged: ((Set<BetTarget>) -> Void)?
    }
    let model = BetsSelectionModel()
    let panel = BetsPanelNode()
    var output = Output()
        
    var enabledTargets: Set<BetTarget> = [] {
        didSet { applyEnabledState() }
    }
    
    // MARK: - Public
    func attach(to scene: SKScene) {
        panel.position = .zero
        scene.addChild(panel)
        
        panel.buildFixed(
            scene: scene,
            makeNumberButton: { [weak self] n in
                guard let self else { return ToggleButtonNode(textures: Self.stubTextures()) }
                return self.makeNumberButton(n)
            },
            makeBetButton: { [weak self] target in
                guard let self else { return ToggleButtonNode(textures: Self.stubTextures()) }
                return self.makeBetButton(target)
            }
        )
        for (n, btn) in panel.numberButtons {
            let target = BetTarget.number(n)
            bind(btn, to: target)
        }
        for (target, btn) in panel.betButtons {
            bind(btn, to: target)
        }
        if enabledTargets.isEmpty {
            enabledTargets = defaultEnabledAll()
        } else {
            applyEnabledState()
        }
        syncSelectedFromModel()
        updateDerivedState()
    }
    
    func currentPicks() -> Set<BetTarget> {
        model.picks
    }
    
    func clearAll() {
        model.clear()
        updateDerivedState()
        output.onSelectionChanged?(model.picks)
    }
    
    func setBetsEnabled(_ enabled: Bool) {
        panel.setPanelEnabled(enabled)
    }
    
    // MARK: - Binding
    private func bind(_ button: ToggleButtonNode, to target: BetTarget) {
        button.setSelected(model.isSelected(target))
        
        button.onToggle = { [weak self] isSelected in
            guard let self else { return }
            
            if !self.enabledTargets.contains(target) {
                button.setSelected(false)
                return
            }
            self.model.set(target, selected: isSelected)
            self.updateDerivedState()
            self.output.onSelectionChanged?(self.model.picks)
        }
    }
    
    private func syncSelectedFromModel() {
        for (n, btn) in panel.numberButtons {
            btn.setSelected(model.isSelected(.number(n)))
        }
        for (t, btn) in panel.betButtons {
            btn.setSelected(model.isSelected(t))
        }
    }
    
    private func applyEnabledState() {
        for (n, btn) in panel.numberButtons {
            let t = BetTarget.number(n)
            btn.isButtonEnabled = enabledTargets.contains(t)
            if !btn.isButtonEnabled { btn.setSelected(false); model.set(t, selected: false) }
        }
        
        for (t, btn) in panel.betButtons {
            btn.isButtonEnabled = enabledTargets.contains(t)
            if !btn.isButtonEnabled { btn.setSelected(false); model.set(t, selected: false) }
        }
        updateDerivedState()
        output.onSelectionChanged?(model.picks)
    }
    
    private func defaultEnabledAll() -> Set<BetTarget> {
        var s: Set<BetTarget> = []
        
        for n in 1...24 { s.insert(.number(n)) }
        
        s.formUnion([
            .sector(.first8), .sector(.second8), .sector(.third8),
            .sector(.oneToTwelve), .sector(.thirteenToTwentyFour),
            .parity(.even), .parity(.odd),
            .color(.red), .color(.green),
            .result(.miss), .result(.save)
        ])
        return s
    }
}

extension BetsController {
    static func stubTextures() -> ToggleButtonTextures {
        let t = SKTexture(imageNamed: "stub")
        return .init(selectedEnabled: t, selectedDisabled: t)
    }
    
    func makeNumberButton(_ n: Int) -> ToggleButtonNode {
        let isRed = isRedNumber(n)
        let normal = SKTexture(imageNamed: isRed ? "btn_sector_red_disabled" : "btn_sector_green_disabled")
        let selected = SKTexture(imageNamed: isRed ? "btn_sector_red_enabled" : "btn_sector_green_enabled")
        let pack = ToggleButtonTextures(
            selectedEnabled: selected,
            selectedDisabled: normal
        )
        let btn = ToggleButtonNode(textures: pack)
        addLabel(on: btn, text: "\(n)")
        return btn
    }
    
    func makeBetButton(_ target: BetTarget) -> ToggleButtonNode {
        let pack: ToggleButtonTextures
        
        switch target {
            case .sector(.first8):
                pack = sectorPack(enabledName: "btn_sector_1_enabled", disabledName: "btn_sector_1_disabled")
            case .sector(.second8):
                pack = sectorPack(enabledName: "btn_sector_1_enabled", disabledName: "btn_sector_1_disabled")
            case .sector(.third8):
                pack = sectorPack(enabledName: "btn_sector_1_enabled", disabledName: "btn_sector_1_disabled")
            case .sector(.oneToTwelve):
                pack = sectorPack(enabledName: "btn_sector_1_enabled", disabledName: "btn_sector_1_disabled")
            case .sector(.thirteenToTwentyFour):
                pack = sectorPack(enabledName: "btn_sector_1_enabled", disabledName: "btn_sector_1_disabled")
            case .parity(.even), .parity(.odd), .result(.miss), .result(.save):
                pack = sectorPack(enabledName: "btn_sector_2_enabled", disabledName: "btn_sector_2_disabled")
            case .color(.red):
                pack = sectorPack(enabledName: "btn_color_red_enabled", disabledName: "btn_color_red_disabled")
            case .color(.green):
                pack = sectorPack(enabledName: "btn_color_green_enabled", disabledName: "btn_color_green_disabled")
            default:
                pack = Self.stubTextures()
        }
        let btn = ToggleButtonNode(textures: pack)
        
        if let title = target.title, !title.isEmpty {
            addLabel(on: btn, text: title)
        }
        return btn
    }
    
    private func sectorPack(enabledName: String, disabledName: String) -> ToggleButtonTextures {
        let selected = SKTexture(imageNamed: enabledName)
        let normal = SKTexture(imageNamed: disabledName)
        
        return ToggleButtonTextures(
            selectedEnabled: selected,
            selectedDisabled: normal
        )
    }
    
    private func addLabel(on btn: SKSpriteNode, text: String) {
        let label = SKLabelNode(fontNamed: GameConstants.Resources.fontName)
        label.text = text
        label.fontSize = 12
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.position = .zero
        label.zPosition = 2
        btn.addChild(label)
    }
}

extension BetsController {
    private func numbersCovered(by target: BetTarget) -> Set<Int> {
        let gridCols = 6
        let rows = 4
        
        func numbers(inCols colRange: ClosedRange<Int>) -> Set<Int> {
            var s: Set<Int> = []
            for r in 0..<rows {
                for c in colRange {
                    let n = r * gridCols + c + 1
                    s.insert(n)
                }
            }
            return s
        }
        switch target {
            case .sector(.first8):               return numbers(inCols: 0...1)
            case .sector(.second8):              return numbers(inCols: 2...3)
            case .sector(.third8):               return numbers(inCols: 4...5)
            case .sector(.oneToTwelve):          return Set(1...12)
            case .sector(.thirteenToTwentyFour): return Set(13...24)
            case .color(.red):                   return Set((1...24).filter { isRedNumber($0) })
            case .color(.green):                 return Set((1...24).filter { !isRedNumber($0) })
            case .parity(.even):                 return Set((1...24).filter { $0 % 2 == 0 })
            case .parity(.odd):                  return Set((1...24).filter { $0 % 2 == 1 })
            default:                             return []
        }
    }
    
    private func isRedNumber(_ n: Int) -> Bool {
        let gridCols: Int = 6
        let row = (n - 1) / gridCols
        let col = (n - 1) % gridCols
        return (row + col) % 2 == 0
    }
    
    private func activeGroupTargets(from picks: Set<BetTarget>) -> [BetTarget] {
        picks.filter {
            if case .number = $0 { return false }
            return true
        }
    }
    
    private func impliedNumbers(from picks: Set<BetTarget>) -> Set<Int> {
        var result: Set<Int> = []
        for g in activeGroupTargets(from: picks) {
            result.formUnion(numbersCovered(by: g))
        }
        return result
    }
}

extension BetsController {
    private func updateDerivedState() {
        let implied = impliedNumbers(from: model.picks)
        
        if !implied.isEmpty {
            for n in implied {
                model.set(.number(n), selected: false)
            }
        }
        for (n, btn) in panel.numberButtons {
            let t = BetTarget.number(n)
            
            if implied.contains(n) {
                btn.setSelected(true)
                btn.isButtonEnabled = false
            } else {
                btn.isButtonEnabled = enabledTargets.contains(t)
                btn.setSelected(model.isSelected(t))
            }
        }
        for (t, btn) in panel.betButtons {
            btn.isButtonEnabled = enabledTargets.contains(t)
            btn.setSelected(model.isSelected(t))
        }
    }
}

extension BetsController {
    struct Settlement {
        let isNoBet: Bool
        let matched: Set<BetTarget>
        let payout: Int
    }
    
    func settle(outcome: ShotOutcome, stake: Int) -> Settlement {
        let picks = model.picks
        
        guard !picks.isEmpty else {
            return Settlement(isNoBet: true, matched: [], payout: 0)
        }
        let winning = winningTargets(for: outcome)
        let matched = picks.intersection(winning)
        
        let totalMultiplier = matched.reduce(0) { $0 + $1.payoutMultiplier }
        let payout = stake * totalMultiplier
        
        return Settlement(isNoBet: false, matched: matched, payout: payout)
    }
    
    private func winningTargets(for outcome: ShotOutcome) -> Set<BetTarget> {
        switch outcome {
            case .miss:
                return [.result(.miss)]
            case .saved:
                return [.result(.save)]
            case .goal(let n):
                var w: Set<BetTarget> = []
                w.insert(.number(n))
                
                let gridCols = 6
                let col = (n - 1) % gridCols
                
                if col <= 1 { w.insert(.sector(.first8)) }
                else if col <= 3 { w.insert(.sector(.second8)) }
                else { w.insert(.sector(.third8)) }
                
                if (1...12).contains(n) { w.insert(.sector(.oneToTwelve)) }
                else { w.insert(.sector(.thirteenToTwentyFour)) }
                
                w.insert(.parity(n % 2 == 0 ? .even : .odd))
                w.insert(.color(isRedNumber(n) ? .red : .green))
                
                return w
        }
    }
}

extension BetsController {
    func tutorial_raiseAll() {
        panel.bringAllToFront(z: 12)
    }

    func tutorial_raiseTopOnly_andHighlight1to12() {
        panel.bringTopOnlyToFront(z: 12)
        model.set(.sector(.oneToTwelve), selected: true)
        updateDerivedState()
    }

    func tutorial_resetZ() {
        panel.resetZPositions()
    }
}
