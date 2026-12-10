import SwiftData
import SwiftUI

struct LibraryView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: [
        SortDescriptor(\MediaItem.year, order: .reverse),
        SortDescriptor(\MediaItem.month, order: .reverse),
        SortDescriptor(\MediaItem.title)
    ])
    private var items: [MediaItem]

    @State private var filters = FilterState()
    @State private var showingAdd = false
    @State private var showingFilters = false
    @State private var editingItem: MediaItem?
    @State private var itemToDelete: MediaItem?
    @State private var listIdentity = UUID()

    private var finishedItems: [MediaItem] {
        items.filter { $0.status == .finished }
    }

    private var filteredItems: [MediaItem] {
        finishedItems.filter { filters.matches($0) }
    }

    private var sections: [MediaSection] {
        MediaSection.group(filteredItems)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Zaliczone")
                .searchable(text: $filters.searchText, prompt: "Szukaj tytułu lub źródła")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        FilterButton(activeCount: filters.activeCount) {
                            showingFilters = true
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingAdd = true
                        } label: {
                            Label("Dodaj pozycję", systemImage: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showingAdd) {
                    ItemFormView(item: nil, defaultStatus: .finished)
                }
                .sheet(isPresented: $showingFilters) {
                    FilterView(filters: $filters, allItems: items, includeDateFilters: true)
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
            if finishedItems.isEmpty {
                ContentUnavailableView {
                    Label("Brak zaliczonych pozycji", systemImage: "square.stack")
                } description: {
                    Text("Dodaj filmy, seriale, książki lub gry, które już masz za sobą.")
                } actions: {
                    Button("Dodaj pierwszą pozycję") { showingAdd = true }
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

                ForEach(sections) { section in
                    Section {

                        ForEach(section.items) { item in
                            ItemRow(item: item)
                                .id(item.persistentModelID)
                                .contentShape(Rectangle())
                                .onTapGesture { editingItem = item }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button {
                                        requestDeletion(for: item)
                                    } label: {
                                        Label("Usuń", systemImage: "trash")
                                    }
                                    .tint(.red)
                                    Button {
                                        editingItem = item
                                    } label: {
                                        Label("Edytuj", systemImage: "pencil")
                                    }
                                    .tint(.indigo)
                            }
                        }
                    } header: {
                        Text(section.title)
                    }
                }

            }
            .listStyle(.insetGrouped)
            .id(listIdentity)
        }
    }

    private var summary: String {
        if filters.hasActiveFilters {
            return "Pokazano \(filteredItems.count) z \(finishedItems.count)"
        }
        return Formatters.countLabel(finishedItems.count)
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
