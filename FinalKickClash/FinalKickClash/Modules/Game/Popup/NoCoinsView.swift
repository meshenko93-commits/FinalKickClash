//  Created for FinalKickClash in 2026
//  NoCoinsView.swift
//

import SwiftUI
import Combine

// MARK: - NoCoinsView
struct NoCoinsView: View {
    var event: (PopupEvents) -> Void
    
    var body: some View {
        VStack(spacing: Design.value(40)) {
            Spacer()
            titleView
            storeButton
            backButton
        }
        .padding(.bottom, Design.value(30))
    }
    
    private var titleView: some View {
        Text("Not enough coins to make a bet")
            .font(Design.daciaBlack(14))
            .foregroundStyle(.white)
    }
    
    private var storeButton: some View {
        ButtonView {
            event(.storeTapped)
        } view: {
            Image(.btnStoreDialog)
                .resizable()
                .scaledToFit()
                .frame(width: Design.value(100))
        }
        .padding(.bottom, Design.value(20))
    }
    
    private var backButton: some View {
        MainBackButton(title: "continue") {
            event(.returnToGame)
        }
    }
}
