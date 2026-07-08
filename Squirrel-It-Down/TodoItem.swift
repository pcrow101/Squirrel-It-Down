//
//  TodoItem.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import Foundation
import SwiftData

/// A single to-do row belonging to one of the four fixed lists.
///
/// All properties have default values, relationships are avoided, and there
/// are no unique constraints — these are requirements for a SwiftData model
/// that syncs through CloudKit.
@Model
final class TodoItem {
    var id: UUID = UUID()
    var text: String = ""
    var isCompleted: Bool = false
    var dueDate: Date?
    var listTypeRawValue: Int = ListType.doItFirst.rawValue
    var sortOrder: Int = 0
    var createdAt: Date = Date.now

    var listType: ListType {
        get { ListType(rawValue: listTypeRawValue) ?? .doItFirst }
        set { listTypeRawValue = newValue.rawValue }
    }

    init(
        text: String = "",
        isCompleted: Bool = false,
        dueDate: Date? = nil,
        listType: ListType = .doItFirst,
        sortOrder: Int = 0,
        createdAt: Date = .now
    ) {
        self.id = UUID()
        self.text = text
        self.isCompleted = isCompleted
        self.dueDate = dueDate
        self.listTypeRawValue = listType.rawValue
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}
