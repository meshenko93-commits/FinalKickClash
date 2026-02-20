//  Created for FinalKickClash in 2026
//  TutorialSlideNode.swift
//

import SpriteKit

class TutorialSlideNode: SKNode {
    let dimNode: SKSpriteNode = {
        let node = SKSpriteNode(texture: .init(image: .dialogOverlayBlue))
        node.zPosition = 11
        node.isUserInteractionEnabled = false
        return node
    }()

    private let blockerNode = FullScreenTouchBlockerNode()

    var onTap: (() -> Void)? {
        didSet { blockerNode.onTap = onTap }
    }

    override init() {
        super.init()
        isUserInteractionEnabled = false

        addChild(dimNode)
        addChild(blockerNode)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// ВЫЗЫВАЙ ПОСЛЕ ДОБАВЛЕНИЯ В СЦЕНУ
    func layout(in scene: SKScene) {
        dimNode.size = scene.size
        dimNode.position = .zero

        blockerNode.update(size: scene.size)
        blockerNode.position = .zero
        blockerNode.zPosition = 10_000
    }
}

final class FullScreenTouchBlockerNode: SKSpriteNode {
    var onTap: (() -> Void)?

    init() {
        super.init(texture: nil, color: .clear, size: .zero)
        isUserInteractionEnabled = true
        name = "FullScreenTouchBlockerNode"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(size: CGSize) {
        self.size = size
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        onTap?()
    }
}
