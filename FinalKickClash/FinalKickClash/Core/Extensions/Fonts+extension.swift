//  Fonts+extension.swift
//

import SwiftUI

//MARK: - Font
extension Font {
    static func daciaBlack(size: CGFloat) -> Self {
        .custom("DaciaSpirit-Black", size: size)
    }
    
    static func daciaBold(size: CGFloat) -> Self {
        .custom("DaciaSpirit-Bold", size: size)
    }
    
    static func daciaLight(size: CGFloat) -> Self {
        .custom("DaciaSpirit-Light", size: size)
    }
    
    static func daciaRegular(size: CGFloat) -> Self {
        .custom("DaciaSpirit-Regular", size: size)
    }
}
