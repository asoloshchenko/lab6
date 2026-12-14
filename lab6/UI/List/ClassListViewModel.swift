import Foundation
import Observation

@Observable
final class ClassListViewModel {
    enum State {
        case loading
        case success([ClassRef])
        case failure(String)
    }

    private let api = DndAPI()
    private let cache = DndCache()
    private(set) var state: State = .loading
    private(set) var isShowingCachedData = false

    func load(isOnline: Bool) async {
        state = .loading
        isShowingCachedData = false

        var loadError: Error = URLError(.notConnectedToInternet)

        if isOnline {
            do {
                let response = try await api.fetchClasses()
                try? cache.updateClasses(data: response.data)
                state = .success(response.classes)
                return
            } catch {
                loadError = error
            }
        }

        if let cached = try? cache.loadClasses(), !cached.isEmpty {
            isShowingCachedData = true
            state = .success(cached)
        } else {
            state = .failure(networkErrorMessage(loadError))
        }
    }
}
