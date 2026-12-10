import Foundation
import SwiftData

@Model
final class Source {
    var name: String = ""
    var createdAt: Date = Date()
    var isArchived: Bool = false
    var supportedKindsRaw: String = MediaKind.allCases.map(\.rawValue).joined(separator: ",")

    @Relationship(deleteRule: .nullify, inverse: \MediaItem.source)
    var items: [MediaItem]? = []

    init(
        name: String = "",
        createdAt: Date = Date(),
        isArchived: Bool = false,
        supportedKinds: Set<MediaKind> = Set(MediaKind.allCases)
    ) {
        self.name = name
        self.createdAt = createdAt
        self.isArchived = isArchived
        self.supportedKindsRaw = MediaKind.allCases
            .filter { supportedKinds.contains($0) }
            .map(\.rawValue)
            .joined(separator: ",")
    }

    var supportedKinds: Set<MediaKind> {
        get { Set(supportedKindsRaw.split(separator: ",").compactMap { MediaKind(rawValue: String($0)) }) }
        set {
            supportedKindsRaw = MediaKind.allCases
                .filter { newValue.contains($0) }
                .map(\.rawValue)
                .joined(separator: ",")
        }
    }
}
