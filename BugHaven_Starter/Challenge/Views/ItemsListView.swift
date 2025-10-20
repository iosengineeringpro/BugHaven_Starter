
import SwiftUI

struct ItemsListView: View {
    @StateObject private var vm: ItemsViewModel
    @State private var selection: ItemsViewModel.FetchMode = .callback
    
    let onLogout: () -> Void
    
    init(api: APIClient, onLogout: @escaping () -> Void) {
        _vm = StateObject(wrappedValue: ItemsViewModel(api: api))
        self.onLogout = onLogout
    }
    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    Picker("Mode", selection: $selection) {
                        ForEach(ItemsViewModel.FetchMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selection) {
                        vm.mode = selection
                        vm.reload()
                    }
                    Button("Reload") {
                        vm.reload()
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal)
                
                if vm.isLoading {
                    ProgressView().padding(.top, 8)
                }
                
                if let err = vm.errorMessage {
                    Text(err).foregroundColor(.red).padding(.top, 4)
                }
                
                List(vm.items) { item in
                    VStack(alignment: .leading) {
                        Text(item.title).font(.headline)
                        Text(item.detail).font(.subheadline)
                    }
                }
            }
            .navigationTitle("Items")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Logout") { onLogout() }
                }
            }
            .onAppear {
                vm.mode = selection
                vm.reload()
            }
        }
    }
}
