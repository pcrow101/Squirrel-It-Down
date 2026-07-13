//
//  Squirrel_It_DownApp.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import SwiftUI
import SwiftData

@main
struct Squirrel_It_DownApp: App {
    let modelContainer: ModelContainer = Squirrel_It_DownApp.makeModelContainer()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
        .defaultSize(width: 900, height: 700)
        .windowResizability(.contentSize)

        Settings {
            SettingsView()
        }
    }

    /// Builds a SwiftData `ModelContainer`. When `StorageConfig.useCloudKitSync`
    /// is `true` and a CloudKit container is properly entitled/signed, data
    /// syncs through iCloud; otherwise (the current default) everything is
    /// stored locally on-device only, which needs no paid developer team.
    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([TodoItem.self])

        guard StorageConfig.useCloudKitSync else {
            let localOnlyConfiguration = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            do {
                return try ModelContainer(for: schema, configurations: [localOnlyConfiguration])
            } catch {
                fatalError("Unable to create local ModelContainer: \(error)")
            }
        }

        let cloudConfiguration = ModelConfiguration(
            schema: schema,
            cloudKitDatabase: .automatic
        )

        do {
            return try ModelContainer(for: schema, configurations: [cloudConfiguration])
        } catch {
            print("⚠️ CloudKit-backed ModelContainer failed to initialize: \(error). Falling back to local-only storage.")
            let localConfiguration = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            do {
                return try ModelContainer(for: schema, configurations: [localConfiguration])
            } catch {
                fatalError("Unable to create local ModelContainer: \(error)")
            }
        }
    }
}
