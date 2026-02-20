//  Design.swift
//

import SwiftUI

enum Design {
    static let refHeight: CGFloat = 375

    static var screenScale: CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        return screenHeight / refHeight
    }

    // MARK: - Helpers
    static func value(_ v: CGFloat) -> CGFloat {
        pixelRound(v * screenScale)
    }

    static func size(_ s: CGSize) -> CGSize {
        .init(width: pixelRound(s.width), height: pixelRound(s.height * screenScale))
    }

    private static func pixelRound(_ v: CGFloat) -> CGFloat {
        let s = UIScreen.main.scale
        return (v * s).rounded() / s
    }
    
    static func daciaBlack(_ size: CGFloat) -> Font {
        .daciaBlack(size: value(size))
    }
    
    static func daciaBold(_ size: CGFloat) -> Font {
        .daciaBold(size: value(size))
    }
    
    static func daciaLight(_ size: CGFloat) -> Font {
        .daciaLight(size: value(size))
    }
    
    static func daciaRegular(_ size: CGFloat) -> Font {
        .daciaRegular(size: value(size))
    }
}
