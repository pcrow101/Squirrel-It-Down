//
//  ListType.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import SwiftUI

/// The four fixed to-do lists shown in the 2x2 grid.
enum ListType: Int, Codable, CaseIterable, Identifiable {
    case doItFirst = 0
    case scheduleIt = 1
    case doItAfter = 2
    case waitAndSee = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .doItFirst: return "Do It First"
        case .scheduleIt: return "Schedule It"
        case .doItAfter: return "Do It After"
        case .waitAndSee: return "Wait and See"
        }
    }

    /// Whether this list shows a trailing due-date column.
    var showsDateColumn: Bool {
        self == .scheduleIt
    }

    /// Pastel background color, defined as an asset color so it adapts to light/dark mode.
    var color: Color {
        switch self {
        case .doItFirst: return Color("PastelGreen")
        case .scheduleIt: return Color("PastelOrange")
        case .doItAfter: return Color("PastelBlue")
        case .waitAndSee: return Color("PastelPurple")
        }
    }
}
