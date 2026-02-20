//  Created for FinalKickClash in 2026
//  BalanceView.swift
//

import SwiftUI

struct BalanceView: View {
    @Binding var coins: Int

    var body: some View {
        HStack(spacing: Design.value(6)) {
            Text("balance".uppercased())
                .font(Design.daciaBlack(14))
                .foregroundColor(.white)

            Image(.icCoin)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: Design.value(16))

            Text(coins.formattedString)
                .font(Design.daciaBlack(14))
                .foregroundColor(.customYellow)
        }
    }
}
