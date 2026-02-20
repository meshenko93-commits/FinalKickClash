//StoreManager.swift

import UIKit
import StoreKit
import SwiftyStoreKit
import SwiftUI
import Combine

final class StoreManager: ObservableObject {
    static let shared: StoreManager = .init()
    
    @Published var isPurchaseProcessing: Bool = false
    
    var purchaseEvent: PassthroughSubject<PurchasePayload, Never> = .init()
    var restoreEvent: PassthroughSubject<RestorePurchasesResult, Never> = .init()
    
    private init() {
        observeTransactions()
        SwiftyStoreKit.shouldAddStorePaymentHandler = { _, _ in true }
    }
    
    private func observeTransactions() {
        SwiftyStoreKit.completeTransactions(atomically: true) { [weak self] purchases in
            self?.updatePurchases(purchases)
        }
    }
    
    func purchase(_ product: ProductType) {
        purchase(productId: product.id) { [weak self] purchasedId in
            guard purchasedId == product.id else { return }
            self?.purchaseEvent.send(.coins(product))
        }
    }
    
    func purchase(_ stadium: StadiumSkin) {
        guard let pid = stadium.productId else { return }
        purchase(productId: pid) { [weak self] purchasedId in
            guard purchasedId == pid else { return }
            self?.purchaseEvent.send(.stadium(stadium))
        }
    }
    
    private func purchase(productId: String, onSuccess: @escaping (String) -> Void) {
        isPurchaseProcessing = true
        SwiftyStoreKit.purchaseProduct(productId, quantity: 1, atomically: true) { [weak self] result in
            defer { self?.isPurchaseProcessing = false }
            
            switch result {
                case .success(let purchase):
                    onSuccess(purchase.productId)
                    print("Purchase Success: \(purchase.productId)")
                case .error(let error):
                    self?.handlePurchaseError(error)
                case .deferred(let purchase):
                    print("Deferred: \(purchase.productId)")
            }
        }
    }
    
    func restorePurchases() {
        isPurchaseProcessing = true
        
        SwiftyStoreKit.restorePurchases(atomically: true) { [weak self] results in
            guard let self else { return }
            self.isPurchaseProcessing = false
            
            if let firstFail = results.restoreFailedPurchases.first?.0 {
                self.handlePurchaseError(firstFail)
                self.restoreEvent.send(.error(firstFail))
                return
            }
            
            let restored = results.restoredPurchases
            
            guard !restored.isEmpty else {
                self.restoreEvent.send(.nothingToRestore)
                print("Nothing to restore")
                return
            }
            
            var unique = Set<String>()
            for purchase in restored {
                if purchase.needsFinishTransaction {
                    SwiftyStoreKit.finishTransaction(purchase.transaction)
                }
                unique.insert(purchase.productId)
            }
            
            let productIds = Array(unique)
            self.restoreEvent.send(.restored(productIds: productIds))
            print("Restored: \(productIds)")
        }
    }
    
    static func preload() {
        let _: StoreManager = .shared
    }
}

//MARK: - Private internal functions
private extension StoreManager {
    private func updatePurchases(_ purchases: [Purchase]) {
        for purchase in purchases {
            switch purchase.transaction.transactionState {
                case .purchased, .restored:
                    if purchase.needsFinishTransaction {
                        SwiftyStoreKit.finishTransaction(purchase.transaction)
                    }
                case .failed, .purchasing, .deferred:
                    break // do nothing
                @unknown default:
                    break
            }
        }
    }
    
    private func handlePurchaseError(_ skError: SKError) {
        switch skError.code {
            case .unknown: print("Unknown error. Please contact support")
            case .clientInvalid: print("Not allowed to make the payment")
            case .paymentCancelled: break
            case .paymentInvalid: print("The purchase identifier was invalid")
            case .paymentNotAllowed: print("The device is not allowed to make the payment")
            case .storeProductNotAvailable: print("The product is not available in the current storefront")
            case .cloudServicePermissionDenied: print("Access to cloud service information is not allowed")
            case .cloudServiceNetworkConnectionFailed: print("Could not connect to the network")
            case .cloudServiceRevoked: print("User has revoked permission to use this cloud service")
            default: print((skError as NSError).localizedDescription)
        }
    }
}

enum RestorePurchasesResult {
    case restored(productIds: [String])
    case nothingToRestore
    case error(SKError)
}

enum PurchasePayload {
    case coins(ProductType)
    case stadium(StadiumSkin)
    
    var productId: String {
        switch self {
            case .coins(let p): return p.id
            case .stadium(let s): return s.productId ?? ""
        }
    }
}
