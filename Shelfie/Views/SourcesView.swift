import SwiftData
import SwiftUI

struct SourcesView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: \Source.name) private var sources: [Source]
    @State private var showingSourceEditor = false
    @State private var sourceBeingEdited: Source?
    @State private var sourceEditorSession = UUID()
    @State private var sourceToDelete: Source?
    @State private var sourceToToggleArchive: Source?
    @State private var listIdentity = UUID()

    @State private var alertTitle = "Informacja"
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if activeSources.isEmpty {
                        Text(sources.isEmpty
                             ? "Brak źródeł. Dodaj pierwsze źródło, np. Netflix albo Kino."
                             : "Brak aktywnych źródeł. Możesz przywrócić wybrane w sekcji „Zarchiwizowane”.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(activeSources) { source in
                            sourceRow(source)
                                .id(source.persistentModelID)
                        }
                    }
                } header: {
                    Text("Źródła")
                } footer: {
                    Text("Dotknij źródła, aby zmienić jego nazwę. Liczba po prawej to liczba przypisanych pozycji. Zarchiwizowane źródła nie będą dostępne przy dodawaniu nowych pozycji.")
                }

                Section {
                    if archivedSources.isEmpty {
                        Text("Brak zarchiwizowanych źródeł.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(archivedSources) { source in
                            sourceRow(source)
                                .id(source.persistentModelID)
                        }
                    }
                } header: {
                    Text("Zarchiwizowane")
                } footer: {
                    Text("Zarchiwizowane źródła i ich wpisy pozostają w statystykach. Możesz je przywrócić w dowolnym momencie.")
                }

            }
            .id(listIdentity)
            .navigationTitle("Źródła")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        beginAdd()
                    } label: {
                        Label("Dodaj źródło", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingSourceEditor, onDismiss: {
                sourceBeingEdited = nil
            }) {
                SourceEditorView(source: sourceBeingEdited)
                    .id(sourceEditorSession)
            }
            .alert(
                sourceToDelete != nil
                    ? "Usunąć źródło?"
                    : sourceToToggleArchive?.isArchived == true
                        ? "Przywrócić źródło?"
                        : sourceToToggleArchive != nil
                            ? "Zarchiwizować źródło?"
                            : alertTitle,
                isPresented: Binding(
                    get: { sourceToDelete != nil || sourceToToggleArchive != nil || alertMessage != nil },
                    set: {
                        if !$0 {
                            sourceToDelete = nil
                            sourceToToggleArchive = nil
                            alertMessage = nil
                        }
                    }
                )
            ) {
                if sourceToDelete != nil {
                    Button("Usuń", role: .destructive) { deleteSource() }
                    Button("Anuluj", role: .cancel) { sourceToDelete = nil }
                } else if sourceToToggleArchive?.isArchived == true {
                    Button("Przywróć") { toggleArchiveForSelectedSource() }
                    Button("Anuluj", role: .cancel) { sourceToToggleArchive = nil }
                } else if sourceToToggleArchive != nil {
                    Button("Archiwizuj", role: .destructive) { toggleArchiveForSelectedSource() }
                    Button("Anuluj", role: .cancel) { sourceToToggleArchive = nil }
                } else {
                    Button("OK") { alertMessage = nil }
                }
            } message: {
                if let source = sourceToDelete {
                    Text("Pozycje pozostaną w kolekcji, ale stracą przypisane źródło (dotyczy \(source.items?.count ?? 0) pozycji).")
                } else if let source = sourceToToggleArchive {
                    Text(source.isArchived
                         ? "Źródło „\(source.name)” znów będzie dostępne przy dodawaniu nowych pozycji."
                         : "Dotychczasowe wpisy źródła „\(source.name)” pozostaną bez zmian.")
                } else {
                    Text(alertMessage ?? "")
                }
            }
            .onDisappear {
                listIdentity = UUID()
            }
        }
    }

    private var activeSources: [Source] { sources.filter { !$0.isArchived } }
    private var archivedSources: [Source] { sources.filter(\.isArchived) }

    private func sourceRow(_ source: Source) -> some View {
        HStack {
            Text(source.name)
            Spacer()
            Text("\(source.items?.count ?? 0)")
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .contentShape(Rectangle())
        .onTapGesture { beginRename(source) }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button {
                sourceToToggleArchive = source
            } label: {
                Label(source.isArchived ? "Przywróć" : "Archiwizuj", systemImage: source.isArchived ? "tray.and.arrow.up" : "archivebox")
            }
            .tint(source.isArchived ? .green : .gray)

            Button {
                requestDeletion(for: source)
            } label: {
                Label("Usuń", systemImage: "trash")
            }
            .tint(.red)

            Button {
                beginRename(source)
            } label: {
                Label("Zmień nazwę", systemImage: "pencil")
            }
            .tint(.indigo)
        }
    }

    private func beginAdd() {
        sourceBeingEdited = nil
        sourceEditorSession = UUID()
        showingSourceEditor = true
    }

    private func beginRename(_ source: Source) {
        sourceBeingEdited = source
        sourceEditorSession = UUID()
        showingSourceEditor = true
    }

    private func deleteSource() {
        guard let source = sourceToDelete else { return }
        context.delete(source)
        try? context.save()
        sourceToDelete = nil
    }

    private func toggleArchiveForSelectedSource() {
        guard let source = sourceToToggleArchive else { return }
        source.isArchived.toggle()
        try? context.save()
        sourceToToggleArchive = nil
    }

    private func requestDeletion(for source: Source) {
        var transaction = Transaction()
        transaction.animation = nil
        transaction.disablesAnimations = true
        withTransaction(transaction) { sourceToDelete = source }
    }

    private func showAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
    }
}

