//BackgroundView.swift

import SwiftUI
import Combine

//MARK: - BackgroundViewModel
final class BackgroundViewModel: ObservableObject {
    @Published var skin: StadiumSkin
    
    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        skin = storage.selectedStadiumSkin
        
        storage.events.sink { [weak self] in
            switch $0 {
                case .skinUpdated:
                    self?.skin = self?.storage.selectedStadiumSkin ?? .stadium1
                default: break
            }
        }
        .store(in: &cancellables)
    }
}

//MARK: - BackgroundView
struct BackgroundView: View {
    @StateObject private var viewModel: BackgroundViewModel = .init()
    
    var body: some View {
        Image(viewModel.skin.mainImage)
            .resizable()
            .ignoresSafeArea()
    }
}
