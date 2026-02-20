
//ShopView.swift

import SwiftUI
import Combine

//MARK: - ShopViewModel
final class ShopViewModel: ObservableObject {
    @Published var coinsCount: Int
    @Published var storeManager = StoreManager.shared
    @Published var productItems: [ProductType] = [.item1, .item2, .item3]
   
    @Published var stadiumSkins: [StadiumSkin] = StadiumSkin.allCases
    @Published var selectedSkin: StadiumSkin
    
    @Published var selectedPage: ShopPage = .products
    @Published private(set) var blockerIsActive: Bool = false
    
    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        coinsCount = storage.coinsCount
        selectedSkin = storage.selectedStadiumSkin
        setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        cancellables.insert(storage.events.sink { [weak self] event in
            switch event {
                case .coinsCountUpdated:
                    self?.coinsCount = self?.storage.coinsCount ?? 0
                default: break
            }
        })
        
        cancellables.insert(storeManager.purchaseEvent.sink { [weak self] payload in
            guard let self else { return }
            switch payload {
            case .coins(let product):
                self.storage.coinsCount += product.amount
            case .stadium(let stadium):
                if let pid = stadium.productId {
                    self.storage.unlockStadium(productId: pid)
                }
            }
        })
        
        cancellables.insert(storeManager.restoreEvent.sink { [weak self] result in
            guard let self else { return }
            switch result {
                case .restored(let productIds):
                    productIds.forEach { self.storage.unlockStadium(productId: $0) }
                case .nothingToRestore:
                    break
                case .error:
                    break
            }
        })
        
        storeManager.$isPurchaseProcessing
            .receive(on: RunLoop.main)
            .assign(to: &$blockerIsActive)
    }
    
    func isUnlocked(_ skin: StadiumSkin) -> Bool {
        storage.isStadiumUnlocked(skin)
    }
    
    func selectSkin(_ skin: StadiumSkin) {
        guard isUnlocked(skin) else { return }
        selectedSkin = skin
        storage.selectedStadiumSkin = skin
    }
    
    func buy(_ skin: StadiumSkin) {
        storeManager.purchase(skin)
    }
    
    func buyCoins(_ item: ProductType) {
        storeManager.purchase(item)
    }
    
    func restore() {
        storeManager.restorePurchases()
    }
    
    func selectPage(_ page: ShopPage) {
        selectedPage = page
    }
}

//MARK: - ShopView
struct ShopView: View {
    @StateObject var viewModel: ShopViewModel = .init()

    @EnvironmentObject private var coordinator: AppCoordinator
    
    var body: some View {
        backgroundView
            .overlay(contentView)
            .overlay(alignment: .top) { header }
            .overlay {
                if viewModel.blockerIsActive {
                    Color.black.opacity(0.001)
                        .ignoresSafeArea()
                        .allowsHitTesting(true)
                }
            }
            .transition(.fall(from: .top))
    }
}

extension ShopView {
    private var backgroundView: some View {
        Image(.dialogOverlayBlue)
            .resizable()
            .ignoresSafeArea()
            .scaledToFill()
    }
    
    private var header: some View {
        HeaderView(type: .shop) { event in
            switch event {
                case .share: coordinator.openShare()
                case .back:  coordinator.popOverlay()
                default: break
            }
        }
    }
    
    private var contentView: some View {
        VStack(spacing: Design.value(40)) {
            Spacer()
            BalanceView(coins: $viewModel.coinsCount)
            itemsView
            bottomButtons
        }
        .padding(.bottom, Design.value(30))
    }
    
    @ViewBuilder
    private var itemsView: some View {
        switch viewModel.selectedPage {
            case .products: productsView
            case .skins: stadiumsView
        }
    }
    
    private var productsView: some View {
        HStack(spacing: Design.value(30)) {
            ForEach(viewModel.productItems) { item in
                productItemView(item)
            }
        }
        .padding(.bottom, Design.value(20))
    }
    
    private func productItemView(_ item: ProductType) -> some View {
        ButtonView {
            viewModel.buyCoins(item)
        } view: {
            Image(item.shopImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: Design.value(100))
        }
        .overlay(alignment: .top) {
            Text("buy".uppercased())
                .font(Design.daciaBlack(14))
                .foregroundColor(.white)
                .offset(y: -30)
        }
    }
    
    private var bottomButtons: some View {
        HStack(spacing: 60) {
            coinsButton
            restoreButton
            skinsButton
        }
    }
    
    private var coinsButton: some View {
        MainBackButton(title: "coins") {
            withAnimation {
                viewModel.selectPage(.products)
            }
        }
        .disabled(viewModel.selectedPage == .products)
        .opacity(viewModel.selectedPage == .products ? 0.2 : 1)
    }
    
    private var restoreButton: some View {
        MainBackButton(image: .btnRestore, title: "RESTORE PURCHASES") {
            viewModel.restore()
        }
    }
    
    private var skinsButton: some View {
        MainBackButton(title: "stadium skins") {
            withAnimation {
                viewModel.selectPage(.skins)
            }
        }
        .disabled(viewModel.selectedPage == .skins)
        .opacity(viewModel.selectedPage == .skins ? 0.2 : 1)
    }
}

extension ShopView {
    private var stadiumsView: some View {
        HStack(spacing: Design.value(30)) {
            ForEach(viewModel.stadiumSkins) { skin in
                stadiumItemView(skin)
            }
        }
        .padding(.bottom, Design.value(20))
    }

    private func stadiumItemView(_ skin: StadiumSkin) -> some View {
        let unlocked = viewModel.isUnlocked(skin)
        let selected = (viewModel.selectedSkin == skin)
        
        return ButtonView {
            if unlocked { viewModel.selectSkin(skin) }
            else { viewModel.buy(skin) }
        } view: {
            if unlocked {
                Image(skin.previewShopImage + (selected ? "_enabled" : "_disabled"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: Design.value(100))
            } else {
                Image(skin.previewShopImage + "_buy")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: Design.value(100))
            }
        }
        .overlay(alignment: .top) {
            if !unlocked {
                Text("BUY")
                    .font(Design.daciaBlack(14))
                    .foregroundColor(.white)
                    .offset(y: -30)
            }
        }
    }

}

enum ShopPage: CaseIterable, Identifiable {
    case products
    case skins

    var id: Self { self }
}

#Preview {
    ShopView(viewModel: .init())
}
