import SwiftUI

struct ItemRow: View {
    let item: MediaItem

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(item.kind.tint.opacity(0.15))

                Image(systemName: item.kind.symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(item.kind.tint)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.body.weight(.medium))
                    .lineLimit(2)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if !item.comment.isEmpty {
                    Text(item.comment)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 8)

            if item.status == .finished, item.year > 0 {
                Text(Formatters.shortPeriodLabel(year: item.year, month: item.month))
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.vertical, 2)
    }

    private var subtitle: String {
        var parts = [item.kind.label]
        if let source = item.source?.name {
            parts.append(source)
        }
        return parts.joined(separator: " • ")
    }
}
