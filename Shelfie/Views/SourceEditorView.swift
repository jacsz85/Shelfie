import SwiftData
import SwiftUI

struct SourceEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Query(sort: \Source.name) private var sources: [Source]

    let source: Source?
    var onSave: ((Source) -> Void)?

    @State private var name: String
    @State private var selectedKinds: Set<MediaKind>
    @State private var errorMessage: String?

    init(source: Source?, onSave: ((Source) -> Void)? = nil) {
        self.source = source
        self.onSave = onSave
        _name = State(initialValue: source?.name ?? "")
        _selectedKinds = State(initialValue: source?.supportedKinds ?? [])
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nazwa źródła", text: $name)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("Źródło")
                }

                Section {
                    ForEach(MediaKind.allCases) { kind in
                        Toggle(isOn: Binding(
                            get: { selectedKinds.contains(kind) },
                            set: { isSelected in
                                if isSelected {
                                    selectedKinds.insert(kind)
                                } else {
                                    selectedKinds.remove(kind)
                                }
                            }
                        )) {
                            Label(kind.label, systemImage: kind.symbol)
                        }
                    }
                } footer: {
                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    } else if selectedKinds.isEmpty {
                        Text("Wybierz co najmniej jeden rodzaj treści.")
                    } else {
                        Text("Wybierz rodzaje treści dostępne w tym źródle.")
                    }
                }
            }
            .navigationTitle(source == nil ? "Nowe źródło" : "Edytuj źródło")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedKinds.isEmpty)
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                if source == nil {
                    errorMessage = nil
                }
            }
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let duplicate = sources.first {
            $0.name.caseInsensitiveCompare(trimmed) == .orderedSame
                && $0.persistentModelID != source?.persistentModelID
        }

        if let duplicate {
            errorMessage = "Źródło „\(duplicate.name)” już istnieje."
            return
        }

        let savedSource: Source
        if let source {
            source.name = trimmed
            source.supportedKinds = selectedKinds
            savedSource = source
        } else {
            savedSource = Source(name: trimmed, supportedKinds: selectedKinds)
            context.insert(savedSource)
        }

        try? context.save()
        onSave?(savedSource)
        dismiss()
    }
}
