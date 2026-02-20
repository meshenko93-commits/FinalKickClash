//  Created for FinalKickClash in 2026
//  RulesScrollView.swift
//

import SwiftUI

// MARK: - RulesScrollView
struct RulesScrollView: View {
    var body: some View {
        GeometryReader { geo in
            ScrollView(.vertical, showsIndicators: false) {
                Image(.textRules)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width * 0.66)
                    .padding(.vertical, Design.value(30))
                    .padding(.top, Design.value(50))
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}
