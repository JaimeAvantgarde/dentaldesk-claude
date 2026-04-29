import SwiftUI
import DentalDeskClient

struct AppointmentRow: View {
    let appointment: Appointment
    let onChangeStatus: (AppointmentStatus) -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(formattedTime)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                Text(appointment.dentistName)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 110, alignment: .leading)

            Divider()
                .frame(height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(appointment.patientName)
                    .font(.system(size: 14, weight: .medium))
                Text(appointment.reason)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            StatusBadge(status: appointment.status)

            Menu {
                ForEach(AppointmentStatus.allCases, id: \.self) { status in
                    Button(status.displayName) {
                        onChangeStatus(status)
                    }
                    .disabled(status == appointment.status)
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 14))
            }
            .menuStyle(.borderlessButton)
            .frame(width: 24)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }

    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone(identifier: "Europe/Madrid")
        return formatter.string(from: appointment.scheduledAt)
    }
}

struct StatusBadge: View {
    let status: AppointmentStatus

    var body: some View {
        Text(status.displayName)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(background)
            .foregroundStyle(foreground)
            .cornerRadius(6)
    }

    private var background: Color {
        switch status {
        case .pending: return Color.orange.opacity(0.18)
        case .confirmed: return Color.green.opacity(0.18)
        case .cancelled: return Color.red.opacity(0.18)
        }
    }

    private var foreground: Color {
        switch status {
        case .pending: return .orange
        case .confirmed: return .green
        case .cancelled: return .red
        }
    }
}
