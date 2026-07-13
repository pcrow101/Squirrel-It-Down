
//
//  LayoutStyle.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 13/07/2026.
//

import Foundation

/// The arrangement of the four `TodoListCard` sections on screen.
enum LayoutStyle: String, CaseIterable, Identifiable {
    case grid
    case singleColumn

    var id: String { rawValue }

    var label: String {
        switch self {
        case .grid: return "2×2 Grid"
        case .singleColumn: return "Single Column"
        }
    }

    var iconName: String {
        switch self {
        case .grid: return "square.grid.2x2"
        case .singleColumn: return "rectangle.grid.1x2"
        }
    }

    /// The storage key shared between `ContentView` and `SettingsView`.
    static let storageKey = "layoutStyle"
}
