import SwiftUI

struct ClassDetailScreen: View {
    let index: String

    @Environment(NetworkMonitor.self) private var network
    @State private var viewModel = ClassDetailViewModel()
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

            case .success(let detail):
                List {
                    Section("Кость хитов") {
                        Text("d\(detail.hitDie)")
                    }

                    Section("Спасброски") {
                        if detail.savingThrows.isEmpty {
                            Text("—")
                        } else {
                            ForEach(detail.savingThrows) { item in
                                Text(item.name)
                            }
                        }
                    }

                    Section("Начальное снаряжение") {
                        if detail.startingEquipment.isEmpty {
                            Text("—")
                        } else {
                            ForEach(detail.startingEquipment) { entry in
                                Text("\(entry.equipment.name) × \(entry.quantity)")
                            }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(title)
        .toolbarTitleDisplayMode(.inline)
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
        await viewModel.load(index: index, isOnline: network.isOnline)

        if viewModel.isShowingCachedData {
            showOfflineAlert = !network.isOnline
        } else if case .success(_) = viewModel.state {
            showOfflineAlert = false
        }
    }

    private var title: String {
        if case .success(let detail) = viewModel.state {
            return detail.name
        }
        return "Детали"
    }
}
