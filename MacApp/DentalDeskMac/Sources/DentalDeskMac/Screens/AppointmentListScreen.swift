import SwiftUI
import DentalDeskClient

struct AppointmentListScreen: View {
    @ObservedObject var viewModel: AppointmentListViewModel

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                if viewModel.groups.isEmpty {
                    emptyState
                } else {
                    ForEach(viewModel.groups) { group in
                        VStack(alignment: .leading, spacing: 8) {
                            DaySectionHeader(dayKey: group.day)
                            VStack(spacing: 6) {
                                ForEach(group.appointments) { appt in
                                    AppointmentRow(appointment: appt) { newStatus in
                                        Task {
                                            await viewModel.updateStatus(of: appt.id, to: newStatus)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("No hay citas para los filtros seleccionados.")
                .font(.system(size: 14, weight: .medium))
            Text("Crea una nueva con ⌘N o cambia el filtro de estado.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 32)
    }
}
