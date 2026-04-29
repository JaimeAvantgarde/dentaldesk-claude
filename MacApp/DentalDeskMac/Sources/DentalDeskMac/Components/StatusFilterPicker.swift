import SwiftUI
import DentalDeskClient

struct StatusFilterPicker: View {
    @Binding var selection: AppointmentStatus?

    var body: some View {
        Picker("Estado", selection: $selection) {
            Text("Todas").tag(AppointmentStatus?.none)
            ForEach(AppointmentStatus.allCases, id: \.self) { status in
                Text(status.displayName).tag(AppointmentStatus?.some(status))
            }
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: 420)
    }
}
