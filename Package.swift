// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MarkdownSwift",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "MarkdownSwift", targets: ["MarkdownSwift"])
    ],
    targets: [
        .target(name: "MarkdownSwift"),
        .testTarget(name: "MarkdownSwiftTests", dependencies: ["MarkdownSwift"])
    ]
)
