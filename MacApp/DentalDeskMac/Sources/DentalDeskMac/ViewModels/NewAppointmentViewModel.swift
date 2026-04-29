import Foundation
import Combine
import DentalDeskClient

@MainActor
public final class NewAppointmentViewModel: ObservableObject {
    @Published public var patientName: String = ""
    @Published public var dentistName: String = ""
    @Published public var reason: String = ""
    @Published public var scheduledAt: Date = Date().addingTimeInterval(60 * 60)
    @Published public private(set) var isSaving: Bool = false
    @Published public private(set) var lastError: String? = nil

    private let service: AppointmentService

    public init(service: AppointmentService) {
        self.service = service
    }

    public var canSubmit: Bool {
        !patientName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !dentistName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !reason.trimmingCharacters(in: .whitespaces).isEmpty
    }

    public func submit() async -> Bool {
        guard canSubmit else { return false }
        isSaving = true
        lastError = nil
        defer { isSaving = false }
        do {
            _ = try await service.create(
                patientName: patientName,
                dentistName: dentistName,
                scheduledAt: scheduledAt,
                reason: reason
            )
            reset()
            return true
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    public func reset() {
        patientName = ""
        dentistName = ""
        reason = ""
        scheduledAt = Date().addingTimeInterval(60 * 60)
    }
}
