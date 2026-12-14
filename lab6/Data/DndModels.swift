import Foundation

struct ClassListResponse: Decodable {
    let results: [ClassRef]
}

struct ClassRef: Decodable, Identifiable, Hashable {
    let index: String
    let name: String

    var id: String { index }
}

struct ClassDetail: Decodable {
    let index: String
    let name: String
    let hitDie: Int
    let savingThrows: [NamedRef]
    let startingEquipment: [StartingEquipmentEntry]
}

struct NamedRef: Decodable, Identifiable {
    let index: String
    let name: String

    var id: String { index }
}

struct StartingEquipmentEntry: Decodable, Identifiable {
    let equipment: NamedRef
    let quantity: Int

    var id: String { equipment.index }
}
