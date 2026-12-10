import SwiftUI

struct FilterChipsRow: View {
    @Binding var filters: FilterState

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let kind = filters.kind {
                    chip(kind.label, symbol: kind.symbol) { filters.kind = nil }
                }

                if let sourceName = filters.sourceName {
                    chip(sourceName.isEmpty ? "Bez źródła" : sourceName, symbol: "tray.full") {
                        filters.sourceName = nil
                    }
                }

                if let year = filters.year {
                    chip(String(year), symbol: "calendar") { filters.year = nil }
                }

                if let month = filters.month {
                    chip(Formatters.monthName(month), symbol: "calendar") { filters.month = nil }
                }

                Button {
                    filters.resetFilters()
                } label: {
                    Text("Wyczyść")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.red)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 4)
        }
        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }

    private func chip(_ title: String, symbol: String, onRemove: @escaping () -> Void) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.caption2)

            Text(title)
                .font(.caption.weight(.medium))
                .lineLimit(1)

            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.indigo.opacity(0.12)))
        .foregroundStyle(.indigo)
    }
}
