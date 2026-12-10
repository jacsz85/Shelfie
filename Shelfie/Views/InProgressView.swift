import SwiftData
import SwiftUI

struct InProgressView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: [SortDescriptor(\MediaItem.createdAt, order: .reverse)])
    private var items: [MediaItem]

    @State private var filters = FilterState()
    @State private var showingAdd = false
    @State private var showingFilters = false
    @State private var editingItem: MediaItem?
    @State private var itemToDelete: MediaItem?
    @State private var listIdentity = UUID()

    private var inProgressItems: [MediaItem] {
        items.filter { $0.status == .inProgress }
    }

    private var filteredItems: [MediaItem] {
        inProgressItems.filter { filters.matches($0) }
    }

    private var summary: String {
        filters.hasActiveFilters
            ? "Pokazano \(filteredItems.count) z \(inProgressItems.count)"
            : Formatters.countLabel(inProgressItems.count)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("W trakcie")
                .searchable(text: $filters.searchText, prompt: "Szukaj tytułu lub źródła")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        FilterButton(activeCount: filters.activeCount) {
                            showingFilters = true
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showingAdd = true } label: {
                            Label("Dodaj pozycję", systemImage: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showingAdd) {
                    ItemFormView(item: nil, defaultStatus: .inProgress)
                }
                .sheet(isPresented: $showingFilters) {
                    FilterView(filters: $filters, allItems: items, includeDateFilters: false)
                }
                .sheet(item: $editingItem) { item in
                    ItemFormView(item: item, defaultStatus: item.status)
                }
                .alert(
                    "Usunąć tę pozycję?",
                    isPresented: Binding(
                        get: { itemToDelete != nil },
                        set: { if !$0 { itemToDelete = nil } }
                    )
                ) {
                    Button("Usuń", role: .destructive) { deleteSelectedItem() }
                    Button("Anuluj", role: .cancel) { itemToDelete = nil }
                } message: {
                    Text(itemToDelete?.title ?? "Tej operacji nie można cofnąć.")
                }
        }
        .onDisappear { listIdentity = UUID() }
    }

    @ViewBuilder
    private var content: some View {
        if filteredItems.isEmpty {
            if inProgressItems.isEmpty {
                ContentUnavailableView {
                    Label("Brak pozycji w trakcie", systemImage: "play.circle")
                } description: {
                    Text("Dodaj pozycje, które właśnie oglądasz, czytasz lub w które grasz.")
                } actions: {
                    Button("Dodaj pozycję") { showingAdd = true }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                ContentUnavailableView {
                    Label("Brak wyników", systemImage: "line.3.horizontal.decrease.circle")
                } description: {
                    Text("Żadna pozycja nie pasuje do wybranych filtrów.")
                } actions: {
                    Button("Wyczyść filtry") { filters.resetAll() }
                }
            }
        } else {
            List {
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                if filters.hasActiveFilters {
                    FilterChipsRow(filters: $filters)
                }

                Section {
                    ForEach(filteredItems) { item in
                        ItemRow(item: item)
                            .id(item.persistentModelID)
                            .contentShape(Rectangle())
                            .onTapGesture { editingItem = item }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button { markFinished(item) } label: {
                                    Label("Zaliczone", systemImage: "checkmark")
                                }
                                .tint(.green)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button { requestDeletion(for: item) } label: {
                                    Label("Usuń", systemImage: "trash")
                                }
                                .tint(.red)
                                Button { editingItem = item } label: {
                                    Label("Edytuj", systemImage: "pencil")
                                }
                                .tint(.indigo)
                            }
                    }
                }

            }
            .listStyle(.insetGrouped)
            .id(listIdentity)
        }
    }

    private func markFinished(_ item: MediaItem) {
        let now = Date()
        let calendar = Calendar.current
        item.status = .finished
        item.year = calendar.component(.year, from: now)
        item.month = calendar.component(.month, from: now)
        item.updatedAt = now
        try? context.save()
    }

    private func deleteSelectedItem() {
        guard let item = itemToDelete else { return }
        context.delete(item)
        try? context.save()
        itemToDelete = nil
    }

    private func requestDeletion(for item: MediaItem) {
        var transaction = Transaction()
        transaction.animation = nil
        transaction.disablesAnimations = true
        withTransaction(transaction) { itemToDelete = item }
    }

}
