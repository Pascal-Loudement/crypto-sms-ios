// swift-tools-version:5.9
// CRYPTO SMS — Copyright (C) 2026 Pascal LOUDEMENT — AGPL-3.0-only
import PackageDescription

let package = Package(
    name: "CryptoSmsCore",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [.library(name: "CryptoSmsCore", targets: ["CryptoSmsCore"])],
    dependencies: [
        // libsignal officielle, même version que l'application Android (0.109.3), sans modification.
        .package(name: "LibSignalClient", path: "../vendor/libsignal/swift"),
    ],
    targets: [
        .target(name: "CryptoSmsCore", dependencies: ["LibSignalClient"]),
        .testTarget(name: "CryptoSmsCoreTests", dependencies: ["CryptoSmsCore"]),
    ]
)
