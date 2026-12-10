import Foundation
import SwiftData

enum SeedData {
    private static let seededKey = "didSeedDefaultSources"

    static let defaultSourceNames = [
        "Kino",
        "TV",
        "Netflix",
        "HBO Max",
        "Disney+",
        "Prime Video",
        "Apple TV+",
        "Canal+",
        "Książka papierowa",
        "E-book",
        "Audiobook",
        "PC",
        "PlayStation"
    ]

    /// Dodaje domyślne źródła tylko raz. Flaga w UserDefaults sprawia,
    /// że celowe usunięcie wszystkich źródeł nie przywraca ich przy kolejnym starcie.
    @MainActor
    static func seedIfNeeded(in context: ModelContext) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: seededKey) else { return }

        let descriptor = FetchDescriptor<Source>()
        let count = (try? context.fetchCount(descriptor)) ?? 0

        if count == 0 {
            for name in defaultSourceNames {
                context.insert(Source(name: name))
            }
            try? context.save()
        }

        defaults.set(true, forKey: seededKey)
    }
}
