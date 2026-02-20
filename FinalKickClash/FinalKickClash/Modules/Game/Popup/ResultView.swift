//  Created for FinalKickClash in 2026
//  ResultView.swift
//

import SwiftUI

// MARK: - ResultView
struct ResultView: View {
    var roundResult: BetResult
    
    var action: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            titleView
            coinsTitleView
            backButton
        }
        .padding(.bottom, Design.value(30))
    }
    
    private var titleView: some View {
        Text(roundResult.popupTitle)
            .font(Design.daciaBlack(18))
            .foregroundColor(.white)
    }
    
    @ViewBuilder
    private var coinsTitleView: some View {
        if case .win(let coins) = roundResult {
            Text("+" + coins.formattedString + " coins".uppercased())
                .font(Design.daciaBlack(14))
                .foregroundColor(.white)
                .opacity(0.7)
        }
    }
    
    private var backButton: some View {
        MainBackButton(title: "ok") {
            action()
        }
        .padding(.top, Design.value(15))
    }
}
