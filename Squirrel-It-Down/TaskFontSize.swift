//
//  TaskFontSize.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 13/07/2026.
//

import Foundation

/// User-selectable text size for task rows across all four lists.
enum TaskFontSize: String, CaseIterable, Identifiable {
    case small
    case medium
    case large
    case extraLarge

    var id: String { rawValue }

    var label: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        case .extraLarge: return "Extra Large"
        }
    }

    /// Point size applied to the task text field.
    var pointSize: CGFloat {
        switch self {
        case .small: return 12
        case .medium: return 14
        case .large: return 17
        case .extraLarge: return 21
        }
    }

    /// This case's position among `allCases`, used to step up/down.
    var stepIndex: Int {
        TaskFontSize.allCases.firstIndex(of: self) ?? 0
    }

    var isSmallest: Bool { self == TaskFontSize.allCases.first }
    var isLargest: Bool { self == TaskFontSize.allCases.last }

    var smaller: TaskFontSize {
        let cases = TaskFontSize.allCases
        let index = max(0, stepIndex - 1)
        return cases[index]
    }

    var larger: TaskFontSize {
        let cases = TaskFontSize.allCases
        let index = min(cases.count - 1, stepIndex + 1)
        return cases[index]
    }

    /// The storage key shared between `ContentView`, `SettingsView`, and `ListRow`.
    static let storageKey = "taskFontSize"
}
