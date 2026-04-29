import SwiftUI
import DentalDeskClient

struct NewAppointmentScreen: View {
    @StateObject private var viewModel: NewAppointmentViewModel
    let onClose: (Bool) -> Void

    init(service: AppointmentService, onClose: @escaping (Bool) -> Void) {
        _viewModel = StateObject(wrappedValue: NewAppointmentViewModel(service: service))
        self.onClose = onClose
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Nueva cita")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Button("Cancelar") { onClose(false) }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 8)
            Divider()

            Form {
                Section {
                    TextField("Nombre del paciente", text: $viewModel.patientName)
                    TextField("Dentista", text: $viewModel.dentistName)
                    TextField("Motivo", text: $viewModel.reason, axis: .vertical)
                        .lineLimit(2...4)
                }
                Section("Fecha y hora") {
                    DatePicker(
                        "Programada para",
                        selection: $viewModel.scheduledAt,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .environment(\.timeZone, TimeZone(identifier: "Europe/Madrid")!)
                    .datePickerStyle(.graphical)
                }
                if let error = viewModel.lastError {
                    Section {
                        Label(error, systemImage: "exclamationmark.octagon")
                            .foregroundStyle(.red)
                    }
                }
            }
            .padding(.horizontal, 20)
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button {
                    Task {
                        let ok = await viewModel.submit()
                        if ok { onClose(true) }
                    }
                } label: {
                    if viewModel.isSaving {
                        ProgressView().controlSize(.small)
                    } else {
                        Text("Crear cita")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canSubmit || viewModel.isSaving)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .frame(minWidth: 520, minHeight: 540)
    }
}
