import SwiftData
import SwiftUI

struct FilterView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var filters: FilterState
    let allItems: [MediaItem]
    var includeDateFilters: Bool = true

    @Query(sort: \Source.name) private var sources: [Source]

    private var availableYears: [Int] {
        Array(Set(allItems.map(\.year).filter { $0 > 0 })).sorted(by: >)
    }

    private var selectableSources: [Source] {
        guard let kind = filters.kind else { return sources }
        return sources.filter { $0.supportedKinds.contains(kind) }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Rodzaj", selection: $filters.kind) {
                        Text("Wszystkie").tag(MediaKind?.none)
                        ForEach(MediaKind.allCases) { kind in
                            Text(kind.label).tag(Optional(kind))
                        }
                    }
                } header: {
                    Text("Rodzaj")
                }

                Section {
                    Picker("Źródło", selection: $filters.sourceName) {
                        Text("Wszystkie").tag(String?.none)
                        ForEach(selectableSources) { source in
                            Text(source.name).tag(Optional(source.name))
                        }
                        Text("Bez źródła").tag(Optional(""))
                    }
                } header: {
                    Text("Źródło")
                }

                if includeDateFilters {
                    Section {
                        Picker("Rok", selection: $filters.year) {
                            Text("Wszystkie").tag(Int?.none)
                            ForEach(availableYears, id: \.self) { year in
                                Text(String(year)).tag(Optional(year))
                            }
                        }

                        Picker("Miesiąc", selection: $filters.month) {
                            Text("Wszystkie").tag(Int?.none)
                            ForEach(1...12, id: \.self) { month in
                                Text(Formatters.monthName(month)).tag(Optional(month))
                            }
                        }
                    } header: {
                        Text("Data")
                    }
                }

                Section {
                    Button("Wyczyść wszystkie filtry", role: .destructive) {
                        filters.resetFilters()
                    }
                    .disabled(!filters.hasActiveFilters)
                }
            }
            .navigationTitle("Filtry")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: filters.kind) { _, selectedKind in
                guard let selectedKind,
                      let sourceName = filters.sourceName,
                      !sourceName.isEmpty,
                      let selectedSource = sources.first(where: { $0.name == sourceName }),
                      !selectedSource.supportedKinds.contains(selectedKind) else { return }
                filters.sourceName = nil
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Gotowe") { dismiss() }
                }
            }
        }
    }
}
