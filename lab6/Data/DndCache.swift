import CoreData
import CryptoKit
import Foundation

final class DndCache {
    private let context = PersistenceController.shared.container.viewContext

    func loadClasses() throws -> [ClassRef]? {
        guard let data = try data(for: DndPath.classes) else {
            return nil
        }

        return try DndJSON.decoder.decode(ClassListResponse.self, from: data).results
    }

    func updateClasses(data: Data) throws {
        try update(key: DndPath.classes, data: data)
    }

    func loadDetail(index: String) throws -> ClassDetail? {
        guard let data = try data(for: DndPath.classDetail(index)) else {
            return nil
        }

        return try DndJSON.decoder.decode(ClassDetail.self, from: data)
    }

    func updateDetail(index: String, data: Data) throws {
        try update(key: DndPath.classDetail(index), data: data)
    }

    private func data(for key: String) throws -> Data? {
        try response(for: key)?.payload
    }

    private func update(key: String, data: Data) throws {
        let hash = sha256(data)

        do {
            let existing = try response(for: key)

            guard existing?.contentHash != hash else {
                return
            }

            let object = existing ?? CachedResponse(context: context)
            object.key = key
            object.payload = data
            object.contentHash = hash

            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    private func response(for key: String) throws -> CachedResponse? {
        let request = NSFetchRequest<CachedResponse>(entityName: "CachedResponse")
        request.predicate = NSPredicate(format: "key == %@", key)
        request.fetchLimit = 1

        return try context.fetch(request).first
    }

    private func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}

@objc(CachedResponse)
final class CachedResponse: NSManagedObject {
    @NSManaged var key: String
    @NSManaged var payload: Data
    @NSManaged var contentHash: String
}
	
