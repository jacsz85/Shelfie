import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct StatisticsView: View {
    @Query private var items: [MediaItem]
    @Query(sort: \Source.name) private var sources: [Source]

    @State private var selectedYear: Int?
    @State private var selectedMonth: Int?
    @State private var showingBulkDelete = false
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var backupDocument: BackupDocument?
    @State private var alertTitle = "Informacja"
    @State private var alertMessage: String?
    @Environment(\.modelContext) private var context

    private var finishedItems: [MediaItem] {
        items.filter { $0.status == .finished }
    }

    private var availableYears: [Int] {
        Array(Set(finishedItems.map(\.year).filter { $0 > 0 })).sorted(by: >)
    }

    private var periodItems: [MediaItem] {
        finishedItems.filter { item in
            (selectedYear == nil || item.year == selectedYear) &&
            (selectedMonth == nil || item.month == selectedMonth)
        }
    }

    private var sourceStatistics: [SourceStatistic] {
        let grouped = Dictionary(grouping: periodItems) { $0.source?.name ?? "Bez źródła" }
        return grouped.map { SourceStatistic(name: $0.key, count: $0.value.count) }
            .sorted {
                if $0.count == $1.count {
                    return $0.name.localizedStandardCompare($1.name) == .orderedAscending
                }
                return $0.count > $1.count
            }
    }

    private var periodTitle: String {
        switch (selectedYear, selectedMonth) {
        case let (year?, month?): return "\(Formatters.monthName(month)) \(year)"
        case let (year?, nil): return "Rok \(year)"
        case let (nil, month?): return "\(Formatters.monthName(month)), wszystkie lata"
        case (nil, nil): return "Cały okres"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Rok", selection: $selectedYear) {
                        Text("Wszystkie lata").tag(nil as Int?)
                        ForEach(availableYears, id: \.self) { year in
                            Text(String(year)).tag(Optional(year))
                        }
                    }

                    Picker("Miesiąc", selection: $selectedMonth) {
                        Text("Cały rok").tag(nil as Int?)
                        ForEach(1...12, id: \.self) { month in
                            Text(Formatters.monthName(month)).tag(Optional(month))
                        }
                    }
                } header: {
                    Text("Okres")
                }

                Section {
                    LabeledContent("Ukończone pozycje", value: Formatters.countLabel(periodItems.count))
                } header: {
                    Text(periodTitle)
                } footer: {
                    Text("Statystyki uwzględniają pozycje oznaczone jako „Zaliczone”.")
                }

                Section("Rodzaje treści") {
                    ForEach(MediaKind.allCases) { kind in
                        StatisticsBarRow(
                            title: kind.pluralLabel,
                            symbol: kind.symbol,
                            count: periodItems.filter { $0.kind == kind }.count,
                            total: periodItems.count,
                            tint: kind.tint
                        )
                    }
                }

                Section("Źródła") {
                    if sourceStatistics.isEmpty {
                        Text("Brak danych dla wybranego okresu.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(sourceStatistics) { statistic in
                            StatisticsBarRow(
                                title: statistic.name,
                                symbol: "tray",
                                count: statistic.count,
                                total: periodItems.count,
                                tint: .indigo
                            )
                        }
                    }
                }

                Section {
                    Button {
                        exportBackup()
                    } label: {
                        Label("Eksportuj kopię zapasową", systemImage: "square.and.arrow.up")
                    }

                    Button {
                        showImporter = true
                    } label: {
                        Label("Importuj kopię zapasową", systemImage: "square.and.arrow.down")
                    }
                } header: {
                    Text("Kopia zapasowa")
                } footer: {
                    Text("Zapisuje całą kolekcję i listę źródeł do pliku JSON. Plik możesz trzymać w iCloud Drive i przenieść na inne urządzenie.")
                }
            }
            .navigationTitle("Statystyki")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingBulkDelete = true
                    } label: {
                        Label("Usuń wpisy", systemImage: "trash")
                    }
                    .disabled(items.isEmpty)
                }
            }
            .sheet(isPresented: $showingBulkDelete) {
                BulkDeleteItemsView(items: items)
            }
            .fileExporter(
                isPresented: $showExporter,
                document: backupDocument,
                contentType: .json,
                defaultFilename: Formatters.backupFileName()
            ) { result in
                backupDocument = nil
                switch result {
                case .success:
                    showAlert(title: "Kopia zapasowa", message: "Plik z kopią zapasową został zapisany.")
                case .failure(let error):
                    showAlert(title: "Błąd eksportu", message: error.localizedDescription)
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url): importBackup(from: url)
                case .failure(let error): showAlert(title: "Błąd importu", message: error.localizedDescription)
                }
            }
            .alert(alertTitle, isPresented: Binding(
                get: { alertMessage != nil },
                set: { if !$0 { alertMessage = nil } }
            )) {
                Button("OK") { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private func exportBackup() {
        do {
            backupDocument = BackupDocument(data: try BackupService.makeBackup(items: items, sources: sources))
            showExporter = true
        } catch {
            showAlert(title: "Błąd eksportu", message: error.localizedDescription)
        }
    }

    private func importBackup(from url: URL) {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
        do {
            let result = try BackupService.restore(from: Data(contentsOf: url), context: context)
            showAlert(title: "Import zakończony", message: """
            Dodane pozycje: \(result.addedItems)
            Dodane źródła: \(result.addedSources)
            Pominięte duplikaty: \(result.skippedItems)
            """)
        } catch {
            showAlert(title: "Błąd importu", message: "Nie udało się odczytać pliku kopii zapasowej.\n\(error.localizedDescription)")
        }
    }

    private func showAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
    }
}

private struct SourceStatistic: Identifiable {
    let name: String
    let count: Int
    var id: String { name }
}

private struct StatisticsBarRow: View {
    let title: String
    let symbol: String
    let count: Int
    let total: Int
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Label(title, systemImage: symbol)
                Spacer()
                Text(String(count))
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(count), total: Double(max(total, 1)))
                .tint(tint)
        }
        .padding(.vertical, 3)
    }
}

private struct BulkDeleteItemsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let items: [MediaItem]

    @State private var selectedKind: MediaKind?
    @State private var selectedStatus: WatchStatus?
    @State private var selectedSource: String?
    @State private var selectedYear: Int?
    @State private var selectedMonth: Int?
    @State private var confirmingDelete = false
    @State private var errorMessage: String?

    private var sources: [String] {
        Array(Set(items.compactMap { $0.source?.name })).sorted()
    }

    private var years: [Int] {
        Array(Set(items.map(\.year).filter { $0 > 0 })).sorted(by: >)
    }

    private var matchingItems: [MediaItem] {
        items.filter { item in
            (selectedKind == nil || item.kind == selectedKind) &&
            (selectedStatus == nil || item.status == selectedStatus) &&
            (selectedSource == nil || (selectedSource == "" ? item.source == nil : item.source?.name == selectedSource)) &&
            (selectedYear == nil || item.year == selectedYear) &&
            (selectedMonth == nil || item.month == selectedMonth)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Wybierz wpisy") {
                    Picker("Rodzaj", selection: $selectedKind) {
                        Text("Wszystkie").tag(nil as MediaKind?)
                        ForEach(MediaKind.allCases) { kind in
                            Text(kind.label).tag(Optional(kind))
                        }
                    }

                    Picker("Status", selection: $selectedStatus) {
                        Text("Wszystkie").tag(nil as WatchStatus?)
                        ForEach(WatchStatus.allCases) { status in
                            Text(status.label).tag(Optional(status))
                        }
                    }

                    Picker("Źródło", selection: $selectedSource) {
                        Text("Wszystkie").tag(nil as String?)
                        ForEach(sources, id: \.self) { source in
                            Text(source).tag(Optional(source))
                        }
                        Text("Brak").tag(Optional(""))
                    }

                    Picker("Rok", selection: $selectedYear) {
                        Text("Wszystkie").tag(nil as Int?)
                        ForEach(years, id: \.self) { year in
                            Text(String(year)).tag(Optional(year))
                        }
                    }

                    Picker("Miesiąc", selection: $selectedMonth) {
                        Text("Wszystkie").tag(nil as Int?)
                        ForEach(1...12, id: \.self) { month in
                            Text(Formatters.monthName(month)).tag(Optional(month))
                        }
                    }
                }

                Section {
                    LabeledContent("Pasujące wpisy", value: String(matchingItems.count))
                    Text("Pozostaw wszystkie filtry bez zmian, aby objąć wszystkie wpisy. Usunięcia nie można cofnąć.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("Usuń \(matchingItems.count) wpisów", role: .destructive) {
                        confirmingDelete = true
                    }
                    .disabled(matchingItems.isEmpty)
                }
            }
            .navigationTitle("Usuń wiele wpisów")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
            }
            .alert(
                errorMessage == nil ? "Usunąć \(matchingItems.count) wpisów?" : "Nie udało się usunąć wpisów",
                isPresented: Binding(
                    get: { confirmingDelete || errorMessage != nil },
                    set: {
                        if !$0 {
                            confirmingDelete = false
                            errorMessage = nil
                        }
                    }
                )
            ) {
                if errorMessage == nil {
                    Button("Anuluj", role: .cancel) { confirmingDelete = false }
                    Button("Usuń \(matchingItems.count) wpisów", role: .destructive) {
                        confirmingDelete = false
                        deleteMatchingItems()
                    }
                } else {
                    Button("OK", role: .cancel) { errorMessage = nil }
                }
            } message: {
                Text(errorMessage ?? "Ta operacja jest nieodwracalna.")
            }
        }
    }

    private func deleteMatchingItems() {
        let selectedItems = matchingItems
        for item in selectedItems {
            context.delete(item)
        }

        do {
            try context.save()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
