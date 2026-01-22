// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SiriMacApp",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        .package(url: "https://github.com/nalexn/ViewInspector", from: "0.9.0"),
        .package(url: "https://github.com/jrendel/SwiftKeychainWrapper", from: "4.0.1")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .executableTarget(
            name: "SiriMacApp",
            dependencies: [
                .product(name: "SwiftKeychainWrapper", package: "SwiftKeychainWrapper")
            ],
            exclude: [
                // Unhandled file not used by SwiftPM
                "Info.plist"
            ],
            resources: [
                .process("Assets.xcassets"),
                .process("Preview Content")
            ]),
        .testTarget(
            name: "SiriMacAppTests",
            dependencies: [
                "SiriMacApp",
                .product(name: "ViewInspector", package: "ViewInspector")
            ],
            path: "Tests/SiriMacAppTests",
            exclude: [
                // Disabled test files
                "AnimationErrorHandlingTests.disabled",
                "AnimationModuleSeparationTests.disabled",
                "AppIntentsTests.swift.disabled",
                "CarbonEventTapConsolidatedTests.swift.disabled",
                "ConflictDetectionResolutionTests.swift.disabled",
                "Data/ConfigurationTestDataScenarios.swift.disabled",
                "DocumentationAndDeploymentTests.swift.disabled",
                "ErrorHandlingUserFeedbackTests.swift.disabled",
                "HotkeyConfiguration/Mocks/MockHotkeyPersistence.swift.disabled",
                "HotkeyConfiguration/Mocks/MockHotkeySystem.swift.disabled",
                "HotkeyConfiguration/Mocks/MockHotkeyValidator.swift.disabled",
                "HotkeyConfiguration/Mocks/MockSystemConflictDetector.swift.disabled",
                "MockClassesTests.swift.disabled",
                "MockHotkeySystemTests.swift.disabled",
                "Mocks/MockTDDTrainingEnvironment.swift.disabled",
                "NotificationSystemTests.swift.disabled",
                "ProjectManagementTests.swift.disabled",
                "TaskListSecondColumnTests.disabled",
                "UITests/SettingsUITestFramework.swift.disabled",
                "UserAcceptanceTests.swift.disabled",
                "UserAcceptanceTestStrategyTests.swift.disabled",
                "Utilities/ConfigurationTestUtilities.swift.disabled",
                "VoiceOverAccessibilityTests.swift.disabled",
                // Documentation files
                "README.md"
            ],
            swiftSettings: [
                .unsafeFlags(["-Xfrontend", "-disable-actor-data-race-checks"])
            ]
        ),
        .testTarget(
            name: "SiriMacAppUITests",
            dependencies: ["SiriMacApp"],
            path: "Tests/SiriMacAppUITests",
            exclude: [
                "GlobalAccessibilityUITests.swift.disabled"
            ],
            swiftSettings: [
                .unsafeFlags(["-Xfrontend", "-disable-actor-data-race-checks"])
            ]
        ),
        .testTarget(
            name: "Project2IntegrationTests",
            dependencies: [
                "SiriMacApp"
            ],
            path: "Tests/Project2IntegrationTests",
            exclude: []
        )
    ]
)
