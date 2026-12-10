import Foundation

struct FilterState: Equatable {
    var kind: MediaKind?
    var sourceName: String?
    var year: Int?
    var month: Int?
    var searchText: String = ""

    var activeCount: Int {
        var count = 0
        if kind != nil { count += 1 }
        if sourceName != nil { count += 1 }
        if year != nil { count += 1 }
        if month != nil { count += 1 }
        return count
    }

    var hasActiveFilters: Bool { activeCount > 0 }

    func matches(_ item: MediaItem) -> Bool {
        if let kind, item.kind != kind { return false }

        if let sourceName {
            if sourceName.isEmpty {
                if item.source != nil { return false }
            } else if item.source?.name != sourceName {
                return false
            }
        }

        if let year, item.year != year { return false }
        if let month, item.month != month { return false }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            let matchesTitle = item.title.localizedStandardContains(query)
            let matchesSource = item.source?.name.localizedStandardContains(query) ?? false
            if !matchesTitle && !matchesSource { return false }
        }

        return true
    }

    mutating func resetFilters() {
        kind = nil
        sourceName = nil
        year = nil
        month = nil
    }

    mutating func resetAll() {
        resetFilters()
        searchText = ""
    }
}
