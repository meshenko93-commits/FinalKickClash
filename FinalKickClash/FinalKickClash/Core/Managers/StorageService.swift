
//StorageService.swift

import Foundation
import SwiftUI
import Combine

enum StorageServiceEvents {
    case coinsCountUpdated
    case nitroCountUpdated
    case freezeCountUpdated
    case shieldCountUpdated
    case skinUpdated
}

final class StorageService: ObservableObject {
    static let shared: StorageService = .init()
    
    var events: PassthroughSubject<StorageServiceEvents, Never> = .init()
    private init() {}
    
    @AppStorage("sounds_enable") var soundsEnable: Bool = true {
        didSet { objectWillChange.send() }
    }
    @AppStorage("music_enable") var musicEnable: Bool = true {
        didSet { objectWillChange.send() }
    }
    @AppStorage("buttons_is_enable") var buttonsIsEnable: Bool = true
    
    @AppStorage("first_entry") var firstEntry: Bool = true
    
    
    @AppStorage("win_sum") var winSum: Double = 0
    
    @AppStorage("ball_number") var ballNumber: Int = 0
    
    
    @AppStorage("coins_count") var coinsCount: Int = 0 {
        didSet { events.send(.coinsCountUpdated); objectWillChange.send() }
    }
    @AppStorage("nitro_count") var nitroCount: Int = 0 {
        didSet { events.send(.nitroCountUpdated); objectWillChange.send() }
    }
    @AppStorage("freeze_count") var freezeCount: Int = 0 {
        didSet { events.send(.freezeCountUpdated); objectWillChange.send() }
    }
    @AppStorage("shield_count") var shieldCount: Int = 0 {
        didSet { events.send(.shieldCountUpdated); objectWillChange.send() }
    }
    
    @AppStorage("selected_stadium_skin") var selectedStadiumSkinRaw: String = StadiumSkin.stadium1.rawValue  {
        didSet { events.send(.skinUpdated); objectWillChange.send() }
    }
    
    var selectedStadiumSkin: StadiumSkin {
        get { StadiumSkin(rawValue: selectedStadiumSkinRaw) ?? .stadium1 }
        set { selectedStadiumSkinRaw = newValue.rawValue }
    }
    
    @AppStorage("purchased_stadium_product_ids") private var purchasedStadiumProductIdsRaw: String = "[]"
    
    var purchasedStadiumProductIds: Set<String> {
        get {
            let data = Data(purchasedStadiumProductIdsRaw.utf8)
            let arr = (try? JSONDecoder().decode([String].self, from: data)) ?? []
            return Set(arr)
        }
        set {
            let arr = Array(newValue)
            let data = (try? JSONEncoder().encode(arr)) ?? Data("[]".utf8)
            purchasedStadiumProductIdsRaw = String(decoding: data, as: UTF8.self)
            objectWillChange.send()
        }
    }
    
    func unlockStadium(productId: String) {
        var set = purchasedStadiumProductIds
        set.insert(productId)
        purchasedStadiumProductIds = set
    }
    
    func isStadiumUnlocked(_ skin: StadiumSkin) -> Bool {
        if skin.isDefault { return true }
        guard let pid = skin.productId else { return false }
        return purchasedStadiumProductIds.contains(pid)
    }
}

//MARK: - Preload
extension StorageService {
    static func preload() {
        let _ = SoundsManager.shared
    }
}
