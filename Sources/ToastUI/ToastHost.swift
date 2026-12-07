import SwiftUI

public extension View {
    /// Adds a top-trailing toast overlay to this window's root content.
    func toastHost(_ center: ToastCenter) -> some View {
        modifier(ToastHost(center: center))
    }
}

private struct ToastHost: ViewModifier {
    let center: ToastCenter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.overlay(alignment: .topTrailing) {
            ZStack(alignment: .topTrailing) {
                if let toast = center.pending.first {
                    let count = center.pending.count
                    let depth = min(count - 1, 2)
                    ToastCard(toast: toast, remaining: count - 1) {
                        center.dismiss(toast.id)
                    }
                    .id(toast.id)
                    .background(alignment: .topTrailing) {
                        ForEach(Array((0..<depth).reversed()), id: \.self) { index in
                            let layer = CGFloat(index + 1)
                            Color.clear
                                .modifier(ToastSurface())
                                .scaleEffect(1 - 0.025 * layer, anchor: .topTrailing)
                                .offset(x: 5 * layer, y: 7 * layer)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                    .transition(.opacity)
                    .padding(.top, 12)
                    .padding(.horizontal, 22)
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: center.pending)
        }
        .onChange(of: center.pending.first, initial: true) { _, toast in
            guard let toast else { return }
            let severity = String(localized: toast.severity.title)
            AccessibilityNotification.Announcement("\(severity) — \(toast.message)").post()
        }
    }
}

private struct ToastCard: View {
    let toast: ToastCenter.Toast
    let remaining: Int
    let dismiss: () -> Void
    @State private var messageHeight: CGFloat = 18

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: toast.severity.symbol)
                .foregroundStyle(toast.severity.color)
                .font(.body.weight(.semibold))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                ScrollView {
                    message
                        .fixedSize(horizontal: false, vertical: true)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                            messageHeight = $0
                        }
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: min(messageHeight, 120))
                .accessibilityLabel(Text("\(String(localized: toast.severity.title)) — \(toast.message)"))
                if remaining > 0 {
                    Text("\(remaining) more")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button("Dismiss notification", systemImage: "xmark", action: dismiss)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("Dismiss notification")
        }
        .padding(14)
        .frame(maxWidth: 360)
        .modifier(ToastSurface())
    }

    private var message: some View {
        Text(toast.message)
            .font(.callout)
            .frame(maxWidth: .infinity, alignment: .leading)
            .textSelection(.enabled)
    }
}

private struct ToastSurface: ViewModifier {
    private let shape = RoundedRectangle(cornerRadius: 20)

    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
                .background(.regularMaterial, in: shape)
                .overlay {
                    shape.strokeBorder(.quaternary)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .shadow(color: .black.opacity(0.16), radius: 9, y: 3)
        }
    }
}

private extension ToastCenter.Severity {
    var title: LocalizedStringResource {
        switch self {
        case .info: "Information"
        case .warning: "Warning"
        case .error: "Error"
        }
    }

    var symbol: String {
        switch self {
        case .info: "info.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .error: "exclamationmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .info: .accentColor
        case .warning: .orange
        case .error: .red
        }
    }
}
