// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "swift-toast",
    platforms: [.macOS(.v15)],
    products: [.library(name: "ToastUI", targets: ["ToastUI"])],
    targets: [
        .target(name: "ToastUI"),
        .testTarget(name: "ToastUITests", dependencies: ["ToastUI"]),
    ]
)
