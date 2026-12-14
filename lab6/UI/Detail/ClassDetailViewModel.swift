import Foundation
import Observation

@Observable
final class ClassDetailViewModel {
    enum State {
        case loading
        case success(ClassDetail)
        case failure(String)
    }

    private let api = DndAPI()
    private let cache = DndCache()
    private(set) var state: State = .loading
    private(set) var isShowingCachedData = false

    func load(index: String, isOnline: Bool) async {
        state = .loading
        isShowingCachedData = false

        var loadError: Error = URLError(.notConnectedToInternet)

        if isOnline {
            do {
                let response = try await api.fetchClassDetail(index: index)
                try? cache.updateDetail(index: index, data: response.data)
                state = .success(response.detail)
                return
            } catch {
                loadError = error
            }
        }

        if let cached = try? cache.loadDetail(index: index) {
            isShowingCachedData = true
            state = .success(cached)
        } else {
            state = .failure(networkErrorMessage(loadError))
        }
    }
}
