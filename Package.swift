// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "bot-voucher",
    platforms: [.macOS("15.0")],
    targets: [
        .target(name: "BotVoucher"),
        .executableTarget(name: "bot-voucher", dependencies: ["BotVoucher"]),
        .testTarget(name: "BotVoucherTests", dependencies: ["BotVoucher"], resources: [.copy("Captures")]),
    ]
)
