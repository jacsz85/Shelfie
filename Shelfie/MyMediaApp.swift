import SwiftData
import SwiftUI

@main
struct MyMediaApp: App {
    private let container: ModelContainer

    init() {
        do {
            let schema = Schema([MediaItem.self, Source.self])
            // Synchronizacja iCloud/CloudKit do włączenia później:
            // ModelConfiguration(schema: schema, cloudKitDatabase: .automatic)
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Nie udało się otworzyć bazy danych: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}
