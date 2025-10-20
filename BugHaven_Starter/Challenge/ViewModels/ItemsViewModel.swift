
import Foundation
import Combine

@MainActor
final class ItemsViewModel: ObservableObject {
    enum FetchMode: String, CaseIterable, Identifiable {
        case callback, combine, asyncAwait
        var id: String { rawValue }
    }
    
    @Published var items: [Item] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var mode: FetchMode = .callback
    
    private let api: APIClient
    private let bag = CancelableBag()
    
    init(api: APIClient) {
        self.api = api
    }
    
    func reload() {
        errorMessage = nil
        isLoading = true
        
        switch mode {
        case .callback:
            api.fetchItemsCallback { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let list):
                    self.items = list // BUG: might be on background thread
                case .failure(let err):
                    self.errorMessage = String(describing: err)
                }
                self.isLoading = false
            }
            
        case .combine:
            api.fetchItemsPublisher()
                .sink(receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .finished: break
                    case .failure(let err): self?.errorMessage = String(describing: err)
                    }
                    self?.isLoading = false
                }, receiveValue: { [weak self] list in
                    self?.items = list
                })
                .store(in: &bag.cancellables)
            
        case .asyncAwait:
            Task {
                do {
                    let list = try await api.fetchItemsAsync() // BUG: consider cancellation if user taps repeatedly
                    self.items = list
                } catch {
                    self.errorMessage = String(describing: error)
                }
                self.isLoading = false
            }
        }
    }
}
