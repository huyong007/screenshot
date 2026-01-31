// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "ScreenshotApp",
  platforms: [.macOS(.v12)],
  products: [
    .executable(name: "ScreenshotApp", targets: ["ScreenshotApp"])
  ],
  targets: [
    .executableTarget(
      name: "ScreenshotApp",
      path: "Sources/ScreenshotApp"
    ),
    .testTarget(
      name: "ScreenshotAppTests",
      dependencies: ["ScreenshotApp"],
      path: "Tests/ScreenshotAppTests"
    )
  ]
)
