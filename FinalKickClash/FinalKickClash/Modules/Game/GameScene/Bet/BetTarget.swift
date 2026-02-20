//  Created for FinalKickClash in 2026
//  BetTarget.swift
//

enum Sector: Hashable     { case first8, second8, third8, oneToTwelve, thirteenToTwentyFour }
enum CellColor: Hashable  { case red, green }
enum Parity: Hashable     { case even, odd }
enum ResultPick: Hashable { case miss, save }

enum BetTarget: Hashable {
    case number(Int)          // 1...24
    case sector(Sector)       // 1st8/2nd8/3rd8/1to12/13to24
    case color(CellColor)     // red/green
    case parity(Parity)       // even/odd
    case result(ResultPick)   // miss/save
}

extension BetTarget {
    var title: String? {
        switch self {
            case .sector(.first8):               return "1st 8"
            case .sector(.second8):              return "2nd 8"
            case .sector(.third8):               return "3rd 8"
            case .sector(.oneToTwelve):          return "1 to 12"
            case .sector(.thirteenToTwentyFour): return "13 to 24"
            case .parity(.even):                 return "EVEN"
            case .parity(.odd):                  return "ODD"
            case .result(.miss):                 return "MISS"
            case .result(.save):                 return "SAVE"
            case .color(.green):                 return ""
            case .color(.red):                   return ""
            default:                             return nil
        }
    }
    
    var payoutMultiplier: Int {
        switch self {
            case .number:                                               return 28
            case .sector(.first8), .sector(.second8), .sector(.third8): return 4
            case .sector(.oneToTwelve), .sector(.thirteenToTwentyFour): return 3
            case .color, .parity:                                       return 3
            case .result:                                               return 5
        }
    }
}
