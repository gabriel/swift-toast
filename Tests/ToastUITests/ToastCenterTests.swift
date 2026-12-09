import Foundation
import Testing
import ToastUI

@MainActor
@Test func dismissingOneErrorRevealsTheNextInTheSameWindow() throws {
    let workspace = ToastCenter()
    let settings = ToastCenter()

    workspace.show("Could not reopen the chat.", severity: .error)
    let first = try #require(workspace.pending.first)
    workspace.show("Could not save the draft.", severity: .error)
    workspace.show("Could not reopen the chat.", severity: .error)
    settings.show("Could not save the preference.", severity: .error)

    #expect(workspace.pending.map(\.message) == ["Could not reopen the chat.", "Could not save the draft."])
    workspace.dismiss(first.id)
    #expect(workspace.pending.map(\.message) == ["Could not save the draft."])
    #expect(settings.pending.map(\.message) == ["Could not save the preference."])
}

@MainActor
@Test func reportingLocalizesFailuresAndSilencesCancellation() {
    let center = ToastCenter()

    center.report(CancellationError())
    center.report(CouldNotSave())

    #expect(center.pending.map(\.message) == ["Could not save the project."])
    #expect(center.pending.first?.severity == .error)
}

private struct CouldNotSave: LocalizedError {
    var errorDescription: String? { "Could not save the project." }
}
