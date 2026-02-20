//  Created for FinalKickClash in 2026
//  Bet.swift
//

import SpriteKit

// MARK: - Bet
enum Bet: Int, CaseIterable, Codable, Identifiable {
    case v10 = 10, v20 = 20, v50 = 50, v100 = 100, v200 = 200, v500 = 500, v1000 = 1000

    var id: Int { rawValue }
    var amount: Int { rawValue }
    var title: String { "\(rawValue)" }
    var lowerBid: Bet? { Self.allCases.first }
    var higherBid: Bet? { Self.allCases.last }
}

// MARK: - BetResult
enum BetResult {
    case win(Int)
    case lose
    case noBet
    
    var soundName: SoundName? {
        switch self {
            case .win:   return .win
            case .lose:  return .lose
            case .noBet: return nil
        }
    }

    var popupTitle: String {
        switch self {
            case .win:
                return "your win"
            case .lose:
                return "try again"
            case .noBet:
                return ""
        }
    }
    
    var rippleCacheKey: String? {
        switch self {
        case .win:   return "win"
        case .lose:  return "lose"
        case .noBet: return nil
        }
    }

    var rippleTextureColor: SKColor? {
        switch self {
        case .win:
            return SKColor(red: 0.10, green: 0.95, blue: 0.35, alpha: 1.0)
        case .lose:
            return SKColor(red: 0.98, green: 0.20, blue: 0.25, alpha: 1.0)
        case .noBet:
            return nil
        }
    }

    var color: SKColor? {
        rippleTextureColor
    }
}
