import SwiftUI

enum MediaKind: String, CaseIterable, Identifiable, Codable {
    case movie
    case series
    case book
    case game

    var id: String { rawValue }

    var label: String {
        switch self {
        case .movie: return "Film"
        case .series: return "Serial"
        case .book: return "Książka"
        case .game: return "Gra"
        }
    }

    var pluralLabel: String {
        switch self {
        case .movie: return "Filmy"
        case .series: return "Seriale"
        case .book: return "Książki"
        case .game: return "Gry"
        }
    }

    var finishedLabel: String {
        switch self {
        case .movie, .series: return "Obejrzane"
        case .book: return "Przeczytane"
        case .game: return "Ukończone"
        }
    }

    var symbol: String {
        switch self {
        case .movie: return "film"
        case .series: return "tv"
        case .book: return "book.closed"
        case .game: return "gamecontroller"
        }
    }

    var tint: Color {
        switch self {
        case .movie: return .orange
        case .series: return .indigo
        case .book: return .brown
        case .game: return .pink
        }
    }
}
