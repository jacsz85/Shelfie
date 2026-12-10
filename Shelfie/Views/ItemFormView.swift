import SwiftData
import SwiftUI

struct ItemFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Query(sort: \Source.name) private var sources: [Source]

    let item: MediaItem?
    let defaultStatus: WatchStatus

    @State private var title: String
    @State private var comment: String
    @State private var kind: MediaKind
    @State private var status: WatchStatus
    @State private var year: Int
    @State private var month: Int
    @State private var sourceName: String?
    @State private var showingNewSourceEditor = false
    @State private var showingDeleteConfirmation = false

    private let calendar = Calendar.current

    private var selectableSources: [Source] {
        sources.filter { source in
            (!source.isArchived || item != nil) &&
            (source.supportedKinds.contains(kind) || (item != nil && source.name == sourceName))
        }
    }

    init(item: MediaItem?, defaultStatus: WatchStatus) {
        self.item = item
        self.defaultStatus = defaultStatus

        let now = Date()
        let calendar = Calendar.current

        _title = State(initialValue: item?.title ?? "")
        _comment = State(initialValue: item?.comment ?? "")
        _kind = State(initialValue: item?.kind ?? .movie)
        _status = State(initialValue: item?.status ?? defaultStatus)
        _year = State(initialValue: item?.year ?? calendar.component(.year, from: now))
        _month = State(initialValue: item?.month ?? calendar.component(.month, from: now))
        _sourceName = State(initialValue: item?.source?.name)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Tytuł", text: $title)
                        .textInputAutocapitalization(.sentences)

                    Picker("Rodzaj", selection: $kind) {
                        ForEach(MediaKind.allCases) { kind in
                            Text(kind.label).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Pozycja")
                }

                Section("Komentarz") {
                    TextField("Dodaj komentarz…", text: $comment, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    Picker("Status", selection: $status) {
                        ForEach(WatchStatus.allCases) { status in
                            Text(status.label).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Status")
                } footer: {
                    Text(statusHelp)
                }

                if status == .finished {
                    Section {
                        HStack(spacing: 0) {
                            Picker("Miesiąc", selection: $month) {
                                Text("—").tag(0)
                                ForEach(1...12, id: \.self) { month in
                                    Text(Formatters.monthName(month)).tag(month)
                                }
                            }
                            .pickerStyle(.wheel)
                            .labelsHidden()
                            .frame(maxWidth: .infinity)

                            Picker("Rok", selection: $year) {
                                Text("—").tag(0)
                                ForEach(yearOptions, id: \.self) { year in
                                    Text(String(year)).tag(year)
                                }
                            }
                            .pickerStyle(.wheel)
                            .labelsHidden()
                            .frame(maxWidth: .infinity)
                        }
                        .frame(height: 160)
                    } header: {
                        Text("Data")
                    } footer: {
                        Text("Miesiąc i rok zaliczenia pozycji. Możesz wybrać „—”, aby podać tylko rok lub nie podawać daty.")
                    }
                }

                Section {
                    Picker("Źródło", selection: $sourceName) {
                        Text("Brak").tag(String?.none)
                        ForEach(selectableSources) { source in
                            Text(source.isArchived ? "\(source.name) (zarchiwizowane)" : source.name)
                                .tag(Optional(source.name))
                        }
                    }

                    Button {
                        showingNewSourceEditor = true
                    } label: {
                        Label("Dodaj nowe źródło", systemImage: "plus.circle")
                    }
                } header: {
                    Text("Źródło")
                } footer: {
                    Text("Np. Netflix, Kino, Audible, Steam. Nowe źródła możesz też dodawać w zakładce „Źródła”.")
                }

                if item != nil {
                    Section {
                        Button("Usuń pozycję", role: .destructive) {
                            showingDeleteConfirmation = true
                        }
                    }
                }
            }
            .navigationTitle(item == nil ? "Nowa pozycja" : "Edytuj pozycję")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") { save() }
                        .disabled(trimmedTitle.isEmpty)
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showingNewSourceEditor) {
                SourceEditorView(source: nil) { source in
                    sourceName = source.name
                }
            }
            .alert(
                "Usunąć pozycję?",
                isPresented: $showingDeleteConfirmation
            ) {
                Button("Usuń", role: .destructive) { deleteItem() }
                Button("Anuluj", role: .cancel) {}
            } message: {
                Text("Tej operacji nie można cofnąć.")
            }
            .onChange(of: kind) { _, selectedKind in
                guard let sourceName,
                      let selectedSource = sources.first(where: { $0.name == sourceName }),
                      !selectedSource.supportedKinds.contains(selectedKind) else { return }
                self.sourceName = nil
            }
        }
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var statusHelp: String {
        switch status {
        case .finished: return "Pozycja pojawi się na liście „Zaliczone”."
        case .wishlist: return "Pozycja pojawi się na liście „W planach”."
        case .inProgress: return "Pozycja pojawi się na liście „W trakcie”."
        }
    }

    private var yearOptions: [Int] {
        let current = calendar.component(.year, from: Date())
        return Array((1900...max(1900, current + 1)).reversed())
    }

    private func save() {
        let name = trimmedTitle
        guard !name.isEmpty else { return }

        let target: MediaItem
        if let item {
            target = item
        } else {
            target = MediaItem()
            context.insert(target)
        }

        target.title = name
        target.comment = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        target.kind = kind
        target.status = status
        target.updatedAt = Date()

        if status == .finished {
            target.year = year
            target.month = month
        } else {
            target.year = 0
            target.month = 0
        }

        if let sourceName, !sourceName.isEmpty {
            if let source = sources.first(where: { $0.name == sourceName }) {
                target.source = source
            } else {
                // Świeżo dodane źródło może jeszcze nie być widoczne w wynikach @Query.
                let allSources = (try? context.fetch(FetchDescriptor<Source>())) ?? []
                target.source = allSources.first { $0.name == sourceName }
            }
        } else {
            target.source = nil
        }

        try? context.save()
        dismiss()
    }

    private func deleteItem() {
        guard let item else { return }
        context.delete(item)
        try? context.save()
        dismiss()
    }
}
