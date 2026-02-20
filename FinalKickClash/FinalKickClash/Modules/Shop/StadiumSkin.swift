//  Created for FinalKickClash in 2026
//  RestoreItems.swift
//

import Foundation

enum StadiumSkin: String, CaseIterable, Identifiable, Codable {
    case stadium1
    case stadium2
    case stadium3
    
    var id: String { rawValue }
    
    var mainImage: String {
        switch self {
            case .stadium1: return "bg_main_skin_1"
            case .stadium2: return "bg_main_skin_2"
            case .stadium3: return "bg_main_skin_3"
        }
    }
    
    var previewShopImage: String {
        switch self {
            case .stadium1: return "btn_store_bg_1"
            case .stadium2: return "btn_store_bg_2"
            case .stadium3: return "btn_store_bg_3"
        }
    }
    
    /// productId только у покупных
    var productId: String? {
        switch self {
            case .stadium1: return nil
            case .stadium2: return "stadik1"
            case .stadium3: return "stadik2"
        }
    }
    
    var isDefault: Bool { self == .stadium1 }
}
