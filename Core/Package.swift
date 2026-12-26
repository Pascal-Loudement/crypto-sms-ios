// swift-tools-version:6.0
// CRYPTO SMS — Copyright (C) 2026 Pascal LOUDEMENT — AGPL-3.0-only
import PackageDescription

// Sous Linux (tests du moteur), la bibliothèque Rust officielle libsignal_ffi compilée par swift/build_ffi.sh.
// Sur iOS, elle sera fournie par l'archive précompilée officielle (xcframework).
let ffiDir = Context.packageDirectory + "/../vendor/libsignal/target/debug"

let package = Package(
    name: "CryptoSmsCore",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [.library(name: "CryptoSmsCore", targets: ["CryptoSmsCore"])],
    dependencies: [
        // libsignal officielle, même version que l'application Android (0.109.3), sans modification.
        .package(path: "../vendor/libsignal"),
    ],
    targets: [
        .target(name: "CryptoSmsCore", dependencies: [.product(name: "LibSignalClient", package: "libsignal")]),
        .testTarget(name: "CryptoSmsCoreTests", dependencies: ["CryptoSmsCore"],
                    linkerSettings: [.unsafeFlags(["-L\(ffiDir)"], .when(platforms: [.linux]))]),
    ]
)
