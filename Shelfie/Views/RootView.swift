import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        TabView {
            LibraryView()
                .tabItem { Label("Zaliczone", systemImage: "checkmark.seal") }

            WatchlistView()
                .tabItem { Label("W planach", systemImage: "bookmark") }

            InProgressView()
                .tabItem { Label("W trakcie", systemImage: "play.circle") }

            StatisticsView()
                .tabItem { Label("Statystyki", systemImage: "chart.bar") }

            SourcesView()
                .tabItem { Label("Źródła", systemImage: "tray.full") }
        }
        .tint(.indigo)
        .task {
            SeedData.seedIfNeeded(in: context)
        }
    }
}
