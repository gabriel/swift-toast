# Swift Toast

ToastUI is a SwiftUI library for window-scoped notifications on macOS. It uses native Liquid Glass on macOS 26 and later and system material on macOS 15. The oldest pending message stays readable at the front, with up to two offset glass layers indicating queued notifications.

## UI snapshots

**Single toast in light mode**

![A light macOS workspace window with a dismissible error toast in the top-right corner](docs/images/toast-light.png)

**Queued toasts in dark mode**

![A dark macOS workspace window with an error toast labeled “2 more” and two offset glass layers behind it](docs/images/toast-stack-dark.png)

## Install

Add the package to your macOS target with Xcode, or use Swift Package Manager.

```swift
.package(url: "https://github.com/gabriel/swift-toast.git", from: "0.1.1")
```

Add `.product(name: "ToastUI", package: "swift-toast")` to your target dependencies. Build with Xcode 26 or later.

## Show messages in their originating window

Keep a center in each window's root view and give its children or operation handlers access to that instance. If an asynchronous operation reports a failure, use the same center captured when the operation started.

```swift
import SwiftUI
import ToastUI

struct WorkspaceView: View {
    @State private var toasts = ToastCenter()

    var body: some View {
        Button("Open Chat") {
            toasts.show("This chat is no longer available.", severity: .error)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toastHost(toasts)
    }
}
```

Use `show(_:severity:)` for a message with optional information, warning, or error styling. Use `report(_:)` in a catch block to show the error's localized description. The center ignores task cancellation and coalesces identical pending messages of the same severity. Notifications stay up until dismissed. Attach each center to one host. SwiftUI overlays follow the presentation hierarchy, so attach a separate center to a sheet when its feedback belongs in the sheet.

## Development

Run `swift test` and `swift build -c release` from the package root.

## License

GNU Affero General Public License v3.0. See [LICENSE](LICENSE).
