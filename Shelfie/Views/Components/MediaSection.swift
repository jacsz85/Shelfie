import Foundation

struct MediaSection: Identifiable {
    let year: Int
    let month: Int
    let items: [MediaItem]

    var id: String { "\(year)-\(month)" }

    var title: String {
        Formatters.periodLabel(year: year, month: month)
    }

    static func group(_ items: [MediaItem]) -> [MediaSection] {
        let grouped = Dictionary(grouping: items) { "\($0.year)-\($0.month)" }

        return grouped.values.compactMap { group -> MediaSection? in
            guard let first = group.first else { return nil }

            let sorted = group.sorted {
                $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }

            return MediaSection(year: first.year, month: first.month, items: sorted)
        }
        .sorted { lhs, rhs in
            if lhs.year == rhs.year {
                return lhs.month > rhs.month
            }
            return lhs.year > rhs.year
        }
    }
}
