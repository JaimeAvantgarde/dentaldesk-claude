import SwiftUI
import DentalDeskClient

struct BackendStatusIndicator: View {
    let status: BackendStatusViewModel.Status
    let lastChecked: Date?

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
            if let lastChecked = lastChecked {
                Text("· \(formatted(lastChecked))")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.regularMaterial, in: Capsule())
    }

    private var color: Color {
        switch status {
        case .online: return .green
        case .offline: return .red
        case .unknown: return .gray
        }
    }

    private var label: String {
        switch status {
        case .online: return "Backend en línea"
        case .offline: return "Backend offline"
        case .unknown: return "Comprobando…"
        }
    }

    private func formatted(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter.string(from: date)
    }
}
