import Foundation
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let contents = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        data = contents
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct BackupFile: Codable {
    var version: Int
    var exportedAt: Date
    var sources: [BackupSource]
    var items: [BackupItem]
}

struct BackupSource: Codable {
    var name: String
    var createdAt: Date
    var isArchived: Bool?
    var supportedKinds: [String]?
}

struct BackupItem: Codable {
    var title: String
    var comment: String?
    var kind: String
    var status: String
    var year: Int
    var month: Int
    var createdAt: Date
    var updatedAt: Date
    var sourceName: String?
}

struct RestoreResult {
    var addedItems: Int
    var addedSources: Int
    var skippedItems: Int
}

@MainActor
enum BackupService {
    static func makeBackup(items: [MediaItem], sources: [Source]) throws -> Data {
        let backup = BackupFile(
            version: 1,
            exportedAt: Date(),
            sources: sources.map { source in
                BackupSource(
                    name: source.name,
                    createdAt: source.createdAt,
                    isArchived: source.isArchived,
                    supportedKinds: MediaKind.allCases
                        .filter { source.supportedKinds.contains($0) }
                        .map(\.rawValue)
                )
            },
            items: items.map { item in
                BackupItem(
                    title: item.title,
                    comment: item.comment,
                    kind: item.kindRaw,
                    status: item.statusRaw,
                    year: item.year,
                    month: item.month,
                    createdAt: item.createdAt,
                    updatedAt: item.updatedAt,
                    sourceName: item.source?.name
                )
            }
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(backup)
    }

    static func restore(from data: Data, context: ModelContext) throws -> RestoreResult {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let backup = try decoder.decode(BackupFile.self, from: data)

        let existingSources = try context.fetch(FetchDescriptor<Source>())
        var sourcesByName: [String: Source] = [:]
        for source in existingSources {
            sourcesByName[source.name.lowercased()] = source
        }

        var addedSources = 0
        for backupSource in backup.sources {
            let key = backupSource.name.lowercased()
            guard sourcesByName[key] == nil else { continue }

            let source = Source(
                name: backupSource.name,
                createdAt: backupSource.createdAt,
                isArchived: backupSource.isArchived ?? false,
                supportedKinds: Set(backupSource.supportedKinds?.compactMap(MediaKind.init(rawValue:)) ?? MediaKind.allCases)
            )
            context.insert(source)
            sourcesByName[key] = source
            addedSources += 1
        }

        let existingItems = try context.fetch(FetchDescriptor<MediaItem>())
        var existingKeys = Set(existingItems.map {
            itemKey(title: $0.title, kind: $0.kindRaw, year: $0.year, month: $0.month, source: $0.source?.name)
        })

        var addedItems = 0
        var skippedItems = 0

        for backupItem in backup.items {
            let key = itemKey(
                title: backupItem.title,
                kind: backupItem.kind,
                year: backupItem.year,
                month: backupItem.month,
                source: backupItem.sourceName
            )
            guard !existingKeys.contains(key) else {
                skippedItems += 1
                continue
            }

            let item = MediaItem(
                title: backupItem.title,
                comment: backupItem.comment ?? "",
                kind: MediaKind(rawValue: backupItem.kind) ?? .movie,
                status: WatchStatus(rawValue: backupItem.status) ?? .finished,
                year: backupItem.year,
                month: backupItem.month,
                source: backupItem.sourceName.flatMap { sourcesByName[$0.lowercased()] },
                createdAt: backupItem.createdAt
            )
            item.updatedAt = backupItem.updatedAt
            context.insert(item)
            existingKeys.insert(key)
            addedItems += 1
        }

        try context.save()
        return RestoreResult(addedItems: addedItems, addedSources: addedSources, skippedItems: skippedItems)
    }

    private static func itemKey(title: String, kind: String, year: Int, month: Int, source: String?) -> String {
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedSource = (source ?? "").lowercased()
        return [normalizedTitle, kind, String(year), String(month), normalizedSource].joined(separator: "|")
    }
}
