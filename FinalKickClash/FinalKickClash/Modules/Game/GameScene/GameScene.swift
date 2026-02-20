//GameScene.swift

import SpriteKit
import GameplayKit
import SwiftUI
import Combine

// MARK: - GameScene
final class GameScene: SKScene {
    var viewModel: GameSceneModel?

    // MARK: - Nodes
    private var goalkeeperNode: GoalkeeperNode?
    private var ballNode: SKSpriteNode?
    private var betUpNode: SKSpriteNode?
    private var betDownNode: SKSpriteNode?
    private var gateNode: SKSpriteNode?

    // MARK: - Buttons
    private var betBlockButton: ButtonNode?
    private var startButton: ButtonNode?

    // MARK: - Labels
    private var coinsLabel: SKLabelNode?
    private var betLabel: SKLabelNode?

    // MARK: - Gameplay
    private let betsController = BetsController()
    private var shotResolver = ShotResolver(chances: .classic)
    private let ballPlanner = BallPlanner()

    // MARK: - Ball home snapshot
    private var ballHome: BallSnapshot?

    // MARK: - Trail (afterimages)
    private let trailContainer = SKNode()
    private var trailTimer: Timer?

    // MARK: - Timeline constants
    private let resetDuration: TimeInterval = 0.5

    // MARK: - State
    private enum Phase { case ready, animating, result(BetResult) }
    private var phase: Phase = .ready { didSet { applyPhase(oldValue: oldValue) } }
    
    private var tutorialController: TutorialController?
    
    private var cancellables: Set<AnyCancellable> = []

    // MARK: - Lifecycle
    override func didMove(to view: SKView) {
        configure(view)
        setupGameSubviews()
        setupSubscriptions()
        resetToInitialState()
        preloadTex()
    }
    
    private func configure(_ view: SKView) {
        backgroundColor = .clear
        view.allowsTransparency = true
        view.backgroundColor = .clear
    }

    private func setupSubscriptions() {
        guard let viewModel else { return }

        cancellables.insert(viewModel.$coinsCount.sink { [weak self] value in
            self?.updateCoinsCount(value)
        })

        cancellables.insert(viewModel.$selectedBet.sink { [weak self] bet in
            self?.updateBet(bet)
        })
    }
    
    func resetToInitialState() {
        removeAction(forKey: "roundTimeline")

        stopAfterimageTrail()
        trailContainer.removeAllChildren()

        startResetSequence()
    }
}

// MARK: - Setup
extension GameScene {
    private func setupGameSubviews() {
        setupNodes()
        setupButtons()
        setupLabels()
        setupBets()
        setupGoalkeeper()
        setupTutorialIfNeeded()
    }

    private func setupNodes() {
        ballNode = childNode(withName: "//ballNode") as? SKSpriteNode
        
        betUpNode = childNode(withName: "//betUpNode") as? SKSpriteNode
        
        betDownNode = childNode(withName: "//betDownNode") as? SKSpriteNode
        
        gateNode = childNode(withName: "//gateNode") as? SKSpriteNode

        if let ball = ballNode {
            ball.texture = .init(imageNamed: viewModel?.ballImage ?? "")
            if ballHome == nil {
                ballHome = BallSnapshot.from(ball)
            }
        }
        if trailContainer.parent == nil {
            addChild(trailContainer)
        }
        trailContainer.zPosition = 9
    }

    private func setupButtons() {
        betBlockButton = childNode(withName: "//betBlockButton") as? ButtonNode
        betBlockButton?.action = { [weak self] in self?.betBlockButtonAction() }

        startButton = childNode(withName: "//startButton") as? ButtonNode
        startButton?.action = { [weak self] in self?.startButtonAction() }
    }

    private func setupLabels() {
        coinsLabel = childNode(withName: "//coinsLabel") as? SKLabelNode
        betLabel = childNode(withName: "//betLabel") as? SKLabelNode
        applyFontForLabels(to: self)
    }

    private func setupBets() {
        betsController.attach(to: self)
        betsController.output.onSelectionChanged = { picks in
            print("PICKS:", picks)
        }
    }

    private func setupGoalkeeper() {
        if goalkeeperNode != nil { return }

        let textures = GoalkeeperNode.Textures(
            idle: SKTexture(imageNamed: "obj_player_position_1"),
            stretch: SKTexture(imageNamed: "obj_player_position_2"),
            dive: SKTexture(imageNamed: "obj_player_position_3")
        )
        let gk = GoalkeeperNode(textures: textures)
        addChild(gk)
        
        goalkeeperNode = gk
        goalkeeperNode?.reset()
    }
    
    private func setupTutorialIfNeeded() {
        if let viewModel, viewModel.isFirstEntry {
            let slide1 = TutorialSlideIntro()
            let slide2 = TutorialSlideControls()
            let slide3 = TutorialSlideGoal()
            
            tutorialController = TutorialController(
                slides: [slide1, slide2, slide3]
            )
            tutorialController?.delegate = self
            tutorialController?.start(in: self)
        }
    }
}

// MARK: - UI updates
extension GameScene {
    private func updateCoinsCount(_ value: Int) {
        coinsLabel?.text = value.formattedString

        let maxWidth: CGFloat = 40
        let textWidth = coinsLabel?.calculateAccumulatedFrame().width ?? 0
        if textWidth > maxWidth {
            let scaleFactor = max(0.5, maxWidth / textWidth)
            coinsLabel?.fontSize *= scaleFactor
        }
    }

    private func updateBet(_ newBet: Bet) {
        betLabel?.text = newBet.title

        let isLowerSelected = newBet.lowerBid == newBet
        betDownNode?.alpha = isLowerSelected ? 0.5 : 1.0

        let isHigherSelected = newBet.higherBid == newBet
        betUpNode?.alpha = isHigherSelected ? 0.5 : 1.0
    }

    private func applyFontForLabels(to node: SKNode) {
        if let label = node as? SKLabelNode {
            label.fontName = GameConstants.Resources.fontName
        }
        node.children.forEach { applyFontForLabels(to: $0) }
    }

    private func setStartEnabled(_ enabled: Bool) {
        startButton?.alpha = enabled ? 1.0 : 0.2
        startButton?.isUserInteractionEnabled = enabled
    }
    
    private func applyPhase(oldValue: Phase) {
        switch phase {
            case .ready:
                betsController.setBetsEnabled(true)
                setStartEnabled(true)
            case .animating:
                betsController.setBetsEnabled(false)
                setStartEnabled(false)
            case .result(let betResult):
                applyBetResult(betResult)
        }
    }
    
    private func applyBetResult(_ result: BetResult) {
        switch result {
            case .win(let payout):
                viewModel?.win(with: payout)
            case .lose:
                viewModel?.lose()
            case .noBet:
                startResetSequence()
        }
    }
}

// MARK: - Actions
extension GameScene {
    private func betBlockButtonAction() {
        viewModel?.openBetPanel()
    }

    private func startButtonAction() {
        guard case .ready = phase else { return }
        guard let ctx = makeRoundContextOrFail() else { return }
        phase = .animating

        if ctx.hasBet {
            viewModel?.makeBet(picksSum: ctx.picksSum)
        }
        runRoundTimeline(ctx)
        SoundsManager.shared.playSound(.start)
    }
}

// MARK: - Round orchestration
extension GameScene {
    private struct RoundContext {
        let hasBet: Bool
        let picksSum: Int
        let outcome: ShotOutcome
        let plan: BallFlightPlan
        let targetPoint: CGPoint
        let gateCenter: CGPoint
    }

    private func makeRoundContextOrFail() -> RoundContext? {
        let picksCount = betsController.currentPicks().count
        let hasBet = picksCount > 0

        let stake = viewModel?.selectedBet.amount ?? 0
        let picksSum = hasBet ? (picksCount * stake) : 0

        if hasBet {
            guard hasEnoughCoins(required: picksSum) else {
                viewModel?.notEnoughtCoins()
                return nil
            }
        }
        let outcome = shotResolver.resolve()
        
        guard let plan = ballPlanner.plan(
            outcome: outcome,
            in: self
        ) else {
            return nil
        }
        let targetPoint: CGPoint = {
            switch plan.target {
            case .miss(let p): return p
            case .cell(_, let p): return p
            }
        }()
        let gateCenter = gateNode?.position ?? .zero
        print("Outcome: \(outcome)")
        
        return RoundContext(
            hasBet: hasBet,
            picksSum: picksSum,
            outcome: outcome,
            plan: plan,
            targetPoint: targetPoint,
            gateCenter: gateCenter
        )
    }
    
    private func runRoundTimeline(_ ctx: RoundContext) {
        goalkeeperNode?.appear(at: ctx.gateCenter, duration: resetDuration) { [weak self] in
            let gateRect = self?.gateNode?.calculateAccumulatedFrame() ?? .zero
            self?.goalkeeperNode?.play(outcome: ctx.outcome, gateRect: gateRect)
            
            self?.animateBall(ctx.plan) { [weak self] in
                guard let betResult = self?.resolveBetResult(outcome: ctx.outcome) else { return }
                if let soundName = betResult.soundName {
                    SoundsManager.shared.playSound(soundName)
                }
                self?.showRipple(result: betResult, at: self?.ballNode?.position) {
                    self?.phase = .result(betResult)
                }
            }
        }
    }
        
    private func startResetSequence() {
        phase = .animating
        goalkeeperNode?.disappear(duration: resetDuration)
        animateBallReset(duration: resetDuration) { [weak self] in
            self?.phase = .ready
        }
    }

    private func hasEnoughCoins(required: Int) -> Bool {
        (viewModel?.coinsCount ?? 0) >= required
    }
    
    private func resolveBetResult(outcome: ShotOutcome) -> BetResult {
        let picks = betsController.currentPicks()
        guard !picks.isEmpty else { return .noBet }

        let stake = viewModel?.selectedBet.amount ?? 0
        let settlement = betsController.settle(outcome: outcome, stake: stake)

        return settlement.payout > 0
            ? .win(settlement.payout)
            : .lose
    }
}

// MARK: - Ball animation
extension GameScene {
    private func animateBall(_ plan: BallFlightPlan, completion: (() -> Void)? = nil) {
        guard let ball = ballNode else { completion?(); return }
        let end: CGPoint
        let isMiss: Bool
        
        switch plan.target {
        case .miss(let p): end = p; isMiss = true
        case .cell(_, let p): end = p; isMiss = false
        }
        ball.removeAllActions()
        ball.alpha = 1.0
        ball.zRotation = 0
        ball.setScale(1.0)
        ball.zPosition = 10

        if ball.userData == nil { ball.userData = NSMutableDictionary() }
        ball.userData?["arcStart"] = nil

        startAfterimageTrail()
        SoundsManager.shared.playSound(.move)

        let total = plan.duration
        let spin = SKAction.rotate(byAngle: plan.spin, duration: total)
        let move = SKAction.arcMove(to: end, duration: total, arcHeight: plan.arcHeight)

        let scale = SKAction.scale(to: 0.6, duration: total)
        scale.timingMode = .easeOut

        let alphaAction: SKAction
        
        if isMiss, plan.vanishTailFraction > 0 {
            let tail = max(0.0, min(total, total * plan.vanishTailFraction))
            let wait = max(0.0, total - tail)

            let fade = SKAction.fadeOut(withDuration: tail)
            fade.timingMode = .easeIn
            alphaAction = .sequence([.wait(forDuration: wait), fade])
        } else {
            alphaAction = .wait(forDuration: total)
        }
        let group = SKAction.group([move, spin, scale, alphaAction])

        ball.run(group) { [weak self] in
            self?.stopAfterimageTrail()
            completion?()
        }
    }

    private func animateBallReset(duration: TimeInterval, completion: (() -> Void)? = nil) {
        guard let ball = ballNode, let home = ballHome else {
            completion?()
            return
        }
        stopAfterimageTrail()
        ball.removeAllActions()
        if ball.userData == nil { ball.userData = NSMutableDictionary() }
        ball.userData?["arcStart"] = nil

        let fadeOutDur = min(0.10, duration * 0.25)
        let fadeInDur = min(0.18, duration * 0.45)

        let fadeOut = SKAction.fadeOut(withDuration: fadeOutDur)
        fadeOut.timingMode = .easeOut

        let snapHome = SKAction.run { [weak ball] in
            guard let ball else { return }
            ball.position = home.position
            ball.zPosition = home.zPosition
            ball.zRotation = home.zRotation
            ball.xScale = home.xScale
            ball.yScale = home.yScale
            ball.alpha = 0.0
            ball.userData?["arcStart"] = nil
        }
        let fadeIn = SKAction.fadeAlpha(to: home.alpha, duration: fadeInDur)
        fadeIn.timingMode = .easeOut

        let remain = max(0, duration - fadeOutDur - fadeInDur)
        let wait = SKAction.wait(forDuration: remain)

        let settle = SKAction.sequence([
            .scale(to: home.xScale * 1.02, duration: 0.06),
            .scale(to: home.xScale, duration: 0.08)
        ])
        ball.run(.sequence([fadeOut, snapHome, fadeIn, wait, settle])) {
            completion?()
        }
    }
    
    private func showRipple(
        result: BetResult,
        at position: CGPoint?,
        zPosition: CGFloat = 10,
        completion: @escaping () -> Void
    ) {
        guard
            let position,
            let cacheKey = result.rippleCacheKey,
            let color = result.rippleTextureColor
        else { completion(); return }

        let style: RippleStyle = (cacheKey == "win") ? RipplePresets.win : RipplePresets.lose

        let effect = SKEffectNode()
        effect.zPosition = zPosition
        effect.shouldRasterize = true
        effect.filter = CIFilter(name: "CIGaussianBlur", parameters: [kCIInputRadiusKey: style.blurRadius])
        addChild(effect)

        spawnWaterRipple(
            at: position,
            cacheKey: cacheKey,
            color: color,
            style: style,
            parent: effect
        ) {
            effect.removeFromParent()
            completion()
        }
    }
    
    private func spawnWaterRipple(
        at position: CGPoint,
        cacheKey: String,
        color: SKColor,
        style: RippleStyle,
        parent: SKNode,
        completion: @escaping () -> Void
    ) {
        let texture = RippleTextureCache.shared.texture(
            diameter: style.diameter,
            ringCount: style.ringCount,
            cacheKey: cacheKey,
            color: color
        )

        func makeLayer(scale: CGFloat, z: CGFloat) -> SKSpriteNode {
            let s = SKSpriteNode(texture: texture)
            s.position = position
            s.zPosition = z
            s.alpha = 0.0
            s.setScale(scale)
            s.blendMode = .add
            return s
        }

        let layerA = makeLayer(scale: style.baseScaleA, z: 0)
        let layerB = makeLayer(scale: style.baseScaleB, z: 1)

        parent.addChild(layerA)
        parent.addChild(layerB)

        let wobble = SKAction.repeatForever(.sequence([
            .group([.scaleX(to: 1.02, duration: 0.10), .scaleY(to: 0.98, duration: 0.10)]),
            .group([.scaleX(to: 0.98, duration: 0.10), .scaleY(to: 1.02, duration: 0.10)])
        ]))

        layerA.run(wobble)
        layerB.run(wobble)

        let fadeIn = SKAction.fadeIn(withDuration: 0.06)
        fadeIn.timingMode = .easeOut

        let expandA = SKAction.scale(to: 1.25, duration: style.duration)
        expandA.timingMode = .easeOut

        let expandB = SKAction.scale(to: 1.35, duration: style.duration)
        expandB.timingMode = .easeOut

        let fadeOut = SKAction.fadeOut(withDuration: style.duration * 0.9)
        fadeOut.timingMode = .easeOut

        layerA.run(.sequence([fadeIn, .group([expandA, fadeOut]), .removeFromParent()]))
        layerB.run(.sequence([.wait(forDuration: 0.02), fadeIn, .group([expandB, fadeOut]), .removeFromParent()]),
                   completion: completion)
    }
}

// MARK: - Trail (afterimage ghosts)
extension GameScene {
    private func startAfterimageTrail() {
        stopAfterimageTrail()

        let interval: TimeInterval = 0.015
        trailTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.spawnTrailGhost()
        }
    }

    private func stopAfterimageTrail() {
        trailTimer?.invalidate()
        trailTimer = nil
    }

    private func spawnTrailGhost() {
        guard let ball = ballNode else { return }

        let p = ball.convert(CGPoint.zero, to: self)
        let ghost = SKSpriteNode(texture: ball.texture)
        ghost.size = ball.size
        ghost.xScale = ball.xScale
        ghost.yScale = ball.yScale
        ghost.alpha = 0.42
        ghost.position = p
        ghost.zRotation = ball.zRotation
        ghost.blendMode = .add

        trailContainer.addChild(ghost)

        let fade = SKAction.fadeOut(withDuration: 0.30)
        let scale = SKAction.scale(to: ball.xScale * 0.7, duration: 0.20)
        ghost.run(.group([fade, scale])) { ghost.removeFromParent() }
    }
}

extension GameScene {
    private func preloadTex() {
        RippleAssets.preload()
        
        let node = SKEffectNode()
        node.shouldRasterize = true
        node.filter = CIFilter(name: "CIGaussianBlur", parameters: [kCIInputRadiusKey: 1.0])
        node.alpha = 0.001
        addChild(node)

        let dummy = SKSpriteNode(color: .white, size: CGSize(width: 10, height: 10))
        node.addChild(dummy)
        node.run(.sequence([.wait(forDuration: 0.01), .removeFromParent()]))
    }
}

extension GameScene: TutorialControllerDelegate {
    func tutorialDidShow(step: TutorialStep) {
        switch step {
            case .intro:
                betBlockButton?.zPosition = 12
                betBlockButton?.isUserInteractionEnabled = false
            case .controls:
                betBlockButton?.zPosition = 5
                betBlockButton?.isUserInteractionEnabled = true
                
                betsController.tutorial_raiseAll()
            case .goal:
                startButton?.zPosition = 12
                startButton?.isUserInteractionEnabled = false
                
                betsController.tutorial_raiseTopOnly_andHighlight1to12()
        }
    }
    
    func tutorialDidFinish() {
        startButton?.zPosition = 5
        startButton?.isUserInteractionEnabled = true
        
        betsController.tutorial_resetZ()
        betsController.clearAll()
        
        viewModel?.tutorialDone()
    }
}

// MARK: - BallSnapshot
private struct BallSnapshot {
    let position: CGPoint
    let zPosition: CGFloat
    let xScale: CGFloat
    let yScale: CGFloat
    let alpha: CGFloat
    let zRotation: CGFloat

    static func from(_ node: SKSpriteNode) -> BallSnapshot {
        BallSnapshot(
            position: node.position,
            zPosition: node.zPosition,
            xScale: node.xScale,
            yScale: node.yScale,
            alpha: node.alpha,
            zRotation: node.zRotation
        )
    }
}


import SwiftUI
#Preview {
    GameView(viewModel: .init())
        .environmentObject(AppCoordinator())
}
