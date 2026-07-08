//
//  StorageConfig.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import Foundation

/// Central switch for whether persistence should sync through CloudKit.
///
/// Set this to `true` once you have a paid Apple Developer team configured
/// in Signing & Capabilities (see `Squirrel_It_Down.entitlements` — you'll
/// need to add back the `com.apple.developer.icloud-container-identifiers`
/// and `com.apple.developer.icloud-services` keys there too).
///
/// While `false`, the app stores everything locally on-device only (still
/// via SwiftData), which works with a free/personal signing team and needs
/// no special entitlements.
enum StorageConfig {
    static let useCloudKitSync = false
}
