//  Created for FinalKickClash in 2026
//  RippleFactory.swift
//

import SpriteKit
import UIKit

enum RippleFactory {
    static func makeTexture(
        diameter: CGFloat,
        ringCount: Int,
        color: SKColor
    ) -> SKTexture {

        let uiColor = color as UIColor
        let size = CGSize(width: diameter, height: diameter)
        let renderer = UIGraphicsImageRenderer(size: size)

        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            cg.setAllowsAntialiasing(true)
            cg.setShouldAntialias(true)

            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
            let maxR = min(size.width, size.height) * 0.5

            cg.setFillColor(uiColor.withAlphaComponent(0.10).cgColor)
            cg.fillEllipse(in: CGRect(x: center.x - maxR*0.55, y: center.y - maxR*0.55, width: maxR*1.10, height: maxR*1.10))

            for i in 0..<ringCount {
                let t = CGFloat(i) / CGFloat(max(1, ringCount - 1))
                let r = maxR * (0.18 + t * 0.82)

                let width = (maxR * 0.020) * (1.25 - t * 0.7)
                let alpha = 0.75 * (1.0 - t * 0.85)

                cg.saveGState()
                cg.setShadow(
                    offset: .zero,
                    blur: max(2, width * 6),
                    color: UIColor.white.withAlphaComponent(alpha * 0.55).cgColor
                )

                cg.setStrokeColor(uiColor.withAlphaComponent(alpha).cgColor)
                cg.setLineWidth(width)
                cg.strokeEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
                cg.restoreGState()

                cg.setStrokeColor(UIColor.white.withAlphaComponent(alpha * 0.35).cgColor)
                cg.setLineWidth(max(1, width * 0.55))
                cg.strokeEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
            }
            cg.saveGState()
            cg.setShadow(offset: .zero, blur: 30, color: uiColor.withAlphaComponent(0.22).cgColor)
            cg.setFillColor(UIColor.white.withAlphaComponent(0.10).cgColor)
            cg.fillEllipse(in: CGRect(x: center.x - maxR*0.35, y: center.y - maxR*0.35, width: maxR*0.70, height: maxR*0.70))
            cg.restoreGState()
        }
        let tex = SKTexture(image: img)
        tex.filteringMode = .linear
        return tex
    }
}
