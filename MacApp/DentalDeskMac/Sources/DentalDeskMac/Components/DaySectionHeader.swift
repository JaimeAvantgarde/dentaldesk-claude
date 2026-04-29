import SwiftUI

struct DaySectionHeader: View {
    let dayKey: String

    var body: some View {
        HStack {
            Text(formatted)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
            Spacer()
            Text(dayKey)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
    }

    private var formatted: String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        inputFormatter.timeZone = TimeZone(identifier: "Europe/Madrid")
        guard let date = inputFormatter.date(from: dayKey) else {
            return dayKey
        }
        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "es_ES")
        outputFormatter.timeZone = TimeZone(identifier: "Europe/Madrid")
        outputFormatter.dateFormat = "EEEE d 'de' MMMM"
        return outputFormatter.string(from: date).capitalized
    }
}
