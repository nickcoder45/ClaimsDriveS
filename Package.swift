// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClaimsDriveModules",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(name: "CoreKit", targets: ["CoreKit"]),
        .library(name: "DataKit", targets: ["DataKit"]),
        .library(name: "AuthFeature", targets: ["AuthFeature"]),
        .library(name: "ClaimsFeature", targets: ["ClaimsFeature"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "CoreKit",
            dependencies: [],
            path: "Source/CoreKit"
        ),
        .target(
            name: "DataKit",
            dependencies: ["CoreKit"],
            path: "Source/DataKit",
            resources: [
                .process("Resources/ClaimsDrive.xcdatamodeld")
            ]
        ),
        .target(
            name: "AuthFeature",
            dependencies: ["CoreKit"],
            path: "Source/AuthFeature"
        ),
        .target(
            name: "ClaimsFeature",
            dependencies: ["CoreKit", "DataKit"],
            path: "Source/ClaimsFeature"
        ),
        .executableTarget(
            name: "ClaimsDriveApp",
            dependencies: ["CoreKit", "DataKit", "AuthFeature", "ClaimsFeature"],
            path: "App"
        )
    ]
)
