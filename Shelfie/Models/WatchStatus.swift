import Foundation

enum WatchStatus: String, Codable, CaseIterable, Identifiable {
    case finished
    case wishlist
    case inProgress

    var id: String { rawValue }

    var label: String {
        switch self {
        case .finished: return "Zaliczone"
        case .wishlist: return "W planach"
        case .inProgress: return "W trakcie"
        }
    }
}
