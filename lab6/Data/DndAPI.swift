import Foundation

enum DndPath {
    static let classes = "api/2014/classes"

    static func classDetail(_ index: String) -> String {
        "api/2014/classes/\(index)"
    }
}

enum DndJSON {
    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()
}

struct DndAPI {
    private let baseURL = URL(string: "https://www.dnd5eapi.co")!

    private let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 5
        configuration.timeoutIntervalForResource = 5
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: configuration)
    }()

    func fetchClasses() async throws -> (data: Data, classes: [ClassRef]) {
        let (data, response): (Data, ClassListResponse) = try await get(DndPath.classes)
        return (data, response.results)
    }

    func fetchClassDetail(index: String) async throws -> (data: Data, detail: ClassDetail) {
        let (data, detail): (Data, ClassDetail) = try await get(DndPath.classDetail(index))
        return (data, detail)
    }

    private func get<T: Decodable>(_ path: String) async throws -> (Data, T) {
        let url = baseURL.appending(path: path)
        let (data, response) = try await session.data(from: url)

        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let value = try DndJSON.decoder.decode(T.self, from: data)
        return (data, value)
    }
}

func networkErrorMessage(_ error: Error) -> String {
    guard let urlError = error as? URLError else {
        return "Неизвестная ошибка"
    }

    switch urlError.code {
    case .notConnectedToInternet, .networkConnectionLost:
        return "Нет подключения к интернету"
    case .timedOut:
        return "Сервер не отвечает"
    case .cannotFindHost, .cannotConnectToHost:
        return "Сервер недоступен"
    default:
        return "Не удалось загрузить данные"
    }
}
