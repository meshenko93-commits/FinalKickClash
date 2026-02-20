//  Created for FinalKickClash in 2026
//  TutorialStep.swift
//

import SpriteKit

enum TutorialStep: Int, CaseIterable {
    case intro
    case controls
    case goal
}

protocol TutorialControllerDelegate: AnyObject {
    func tutorialDidShow(step: TutorialStep)
    func tutorialDidFinish()
}

final class TutorialController {
    weak var delegate: TutorialControllerDelegate?

    private let slides: [SKNode]
    private var currentIndex = 0
    private weak var parent: SKNode?

    var isActive = false

    init(slides: [SKNode]) {
        self.slides = slides
    }

    func start(in parent: SKNode) {
        guard !slides.isEmpty else { return }

        self.parent = parent
        isActive = true
        currentIndex = 0

        showSlide(at: currentIndex)
    }

    func handleTap() {
        guard isActive else { return }

        hideCurrentSlide()

        currentIndex += 1

        if currentIndex < slides.count {
            showSlide(at: currentIndex)
        } else {
            finish()
        }
    }
    
    private func showSlide(at index: Int) {
        let slide = slides[index]
        parent?.addChild(slide)
        
        if let scene = parent as? SKScene,
           let tutorialSlide = slide as? TutorialSlideNode {
            tutorialSlide.layout(in: scene)
            tutorialSlide.onTap = { [weak self] in
                self?.handleTap()
            }
        }
        if let step = TutorialStep(rawValue: index) {
            delegate?.tutorialDidShow(step: step)
        }
    }

    private func hideCurrentSlide() {
        slides[currentIndex].removeFromParent()
    }

    private func finish() {
        isActive = false
        delegate?.tutorialDidFinish()
    }
}
