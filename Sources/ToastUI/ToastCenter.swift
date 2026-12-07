import Foundation
import Observation

/// A queue of notifications owned by a single window or presentation.
@MainActor @Observable
public final class ToastCenter {
    public struct Toast: Equatable, Identifiable, Sendable {
        public let id: UUID
        public let message: String
        public let severity: Severity
    }

    public enum Severity: Equatable, Sendable {
        case info, warning, error
    }

    public private(set) var pending: [Toast] = []

    public init() {}

    /// Presents a message until dismissed. Identical pending messages share a card.
    public func show(_ message: String, severity: Severity = .info) {
        let message = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !message.isEmpty, !pending.contains(where: {
            $0.message == message && $0.severity == severity
        }) else { return }
        pending.append(Toast(id: UUID(), message: message, severity: severity))
    }

    /// Presents a localized error. Task cancellation needs no notification.
    public func report(_ error: any Error) {
        guard !(error is CancellationError) else { return }
        show(error.localizedDescription, severity: .error)
    }

    public func dismiss(_ id: Toast.ID) {
        pending.removeAll { $0.id == id }
    }
}
