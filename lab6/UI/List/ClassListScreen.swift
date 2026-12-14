import SwiftUI

struct ClassListScreen: View {
    @Environment(NetworkMonitor.self) private var network
    @State private var viewModel = ClassListViewModel()
    @State private var showOfflineAlert = false

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView()

            case .failure(let message):
                ContentUnavailableView {
                    Label("Не удалось загрузить", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message)
                } actions: {
                    Button("Повторить") {
                        Task { await load() }
                    }
                }

            case .success(let classes):
                List(classes) { item in
                    NavigationLink(value: item) {
                        Text(item.name)
                            .fontWeight(.semibold)
                    }
                }
                .listStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("D&D Классы")
        .navigationDestination(for: ClassRef.self) { item in
            ClassDetailScreen(index: item.index)
        }
        .task {
            await load()
        }
        .onChange(of: network.isOnline) { _, isOnline in
            showOfflineAlert = !isOnline
        }
        .alert("Нет подключения к интернету", isPresented: $showOfflineAlert) {
            Button("Повторить") {
                Task { await load() }
            }
            Button("Закрыть", role: .cancel) {}
        } message: {
            Text("Проверьте подключение и попробуйте снова.")
        }
    }

    private func load() async {
        await viewModel.load(isOnline: network.isOnline)

        if viewModel.isShowingCachedData {
            showOfflineAlert = !network.isOnline
        } else if case .success(_) = viewModel.state {
            showOfflineAlert = false
        }
    }
}

#Preview {
    NavigationStack {
        ClassListScreen()
    }
    .environment(NetworkMonitor())
}
