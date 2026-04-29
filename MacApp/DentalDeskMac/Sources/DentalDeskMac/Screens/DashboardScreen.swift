import SwiftUI
import DentalDeskClient

struct DashboardScreen: View {
    let environment: AppEnvironment

    @StateObject private var listVM: AppointmentListViewModel
    @StateObject private var statusVM: BackendStatusViewModel
    @State private var showNewAppointmentSheet = false

    init(environment: AppEnvironment) {
        self.environment = environment
        _listVM = StateObject(wrappedValue: AppointmentListViewModel(
            service: environment.service,
            groupingService: environment.groupingService
        ))
        _statusVM = StateObject(wrappedValue: BackendStatusViewModel(remote: environment.remote))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                Divider()
                content
            }
            .background(Color(nsColor: .windowBackgroundColor))
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    BackendStatusIndicator(
                        status: statusVM.status,
                        lastChecked: statusVM.lastChecked
                    )
                }
                ToolbarItemGroup(placement: .primaryAction) {
                    Button {
                        Task { await refresh() }
                    } label: {
                        Label("Refrescar", systemImage: "arrow.clockwise")
                    }
                    .keyboardShortcut("r", modifiers: [.command])

                    Button {
                        showNewAppointmentSheet = true
                    } label: {
                        Label("Nueva cita", systemImage: "plus")
                    }
                    .keyboardShortcut("n", modifiers: [.command])
                }
            }
        }
        .sheet(isPresented: $showNewAppointmentSheet) {
            NewAppointmentScreen(service: environment.service) { didCreate in
                showNewAppointmentSheet = false
                if didCreate {
                    Task { await listVM.load() }
                }
            }
        }
        .task {
            await refresh()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Agenda de citas")
                        .font(.system(size: 22, weight: .semibold))
                    Text("Clínica DentalDesk · Europe/Madrid")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            StatusFilterPicker(selection: Binding(
                get: { listVM.statusFilter },
                set: { newValue in
                    Task { await listVM.setFilter(newValue) }
                }
            ))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
    }

    @ViewBuilder
    private var content: some View {
        switch listVM.loadState {
        case .idle, .loading:
            ProgressView("Cargando citas…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            VStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.orange)
                Text("No se pudo cargar la agenda")
                    .font(.system(size: 15, weight: .semibold))
                Text(message)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button("Reintentar") { Task { await refresh() } }
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
        case .loaded:
            AppointmentListScreen(viewModel: listVM)
        }
    }

    private func refresh() async {
        await statusVM.refresh()
        await listVM.load()
    }
}
