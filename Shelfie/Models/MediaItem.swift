import Foundation
import SwiftData

@Model
final class MediaItem {
    var title: String = ""
    var comment: String = ""
    var kindRaw: String = MediaKind.movie.rawValue
    var statusRaw: String = WatchStatus.finished.rawValue
    var year: Int = 0
    var month: Int = 0
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var source: Source?

    init(
        title: String = "",
        comment: String = "",
        kind: MediaKind = .movie,
        status: WatchStatus = .finished,
        year: Int = 0,
        month: Int = 0,
        source: Source? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.title = title
        self.comment = comment
        self.kindRaw = kind.rawValue
        self.statusRaw = status.rawValue
        self.year = year
        self.month = month
        self.source = source
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var kind: MediaKind {
        get { MediaKind(rawValue: kindRaw) ?? .movie }
        set { kindRaw = newValue.rawValue }
    }

    var status: WatchStatus {
        get { WatchStatus(rawValue: statusRaw) ?? .finished }
        set { statusRaw = newValue.rawValue }
    }
}
