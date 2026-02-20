//  Created for FinalKickClash in 2026
//  ToggleButtonNode.swift
//

import SpriteKit

// MARK: - ToggleButtonNode
final class ToggleButtonNode: SKSpriteNode {
    private let soundsManager = SoundsManager.shared

    var onToggle: ((Bool) -> Void)?
    var onTapBegan: (() -> Void)?

    private let texturesPack: ToggleButtonTextures
    private let hasDisabledOverlay: Bool

    private(set) var isToggled: Bool = false {
        didSet { applyVisualState() }
    }

    var isButtonEnabled: Bool = true {
        didSet {
            guard oldValue != isButtonEnabled else { return }
            applyVisualState()
        }
    }

    private lazy var disabledOverlay: SKSpriteNode = {
        let node = SKSpriteNode(color: .black, size: .zero)
        node.alpha = 0.3
        node.zPosition = 10
        node.isHidden = true
        node.isUserInteractionEnabled = false
        return node
    }()

    init(
        textures: ToggleButtonTextures,
        size: CGSize? = nil,
        haveOverlay: Bool = false
    ) {
        self.texturesPack = textures
        self.hasDisabledOverlay = haveOverlay

        let initial = textures.texture(isSelected: false)
        super.init(texture: initial, color: .clear, size: size ?? initial.size())

        isUserInteractionEnabled = true

        if hasDisabledOverlay {
            disabledOverlay.size = self.size
            addChild(disabledOverlay)
        }

        applyVisualState()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public API

    func setSelected(_ value: Bool) {
        guard isToggled != value else { return }
        isToggled = value
    }

    func toggle() {
        setSelected(!isToggled)
    }

    // MARK: - Visuals

    private func applyVisualState() {
        texture = texturesPack.texture(isSelected: isToggled)

        guard hasDisabledOverlay else { return }
        disabledOverlay.isHidden = isButtonEnabled
    }

    // MARK: - Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isButtonEnabled else { return }

        onTapBegan?()
        soundsManager.playSound(.click)
        run(.scale(to: 0.98, duration: 0.06))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        defer { run(.scale(to: 1.0, duration: 0.08)) }

        guard isButtonEnabled, let touch = touches.first else { return }
        let p = touch.location(in: self)
        guard containsExpanded(p) else { return }

        toggle()
        onToggle?(isToggled)
    }

    private func containsExpanded(_ point: CGPoint) -> Bool {
        let halfWidth = size.width / 2
        let halfHeight = size.height / 2
        let margin: CGFloat = 10.0

        let expandedBounds = CGRect(
            x: -halfWidth - margin,
            y: -halfHeight - margin,
            width: size.width + margin * 2,
            height: size.height + margin * 2
        )
        return expandedBounds.contains(point)
    }

    override var size: CGSize {
        didSet {
            guard hasDisabledOverlay else { return }
            disabledOverlay.size = size
        }
    }
}
