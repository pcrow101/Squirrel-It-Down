//
//  ListRow.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import SwiftUI
import SwiftData

/// A single row within a `TodoListCard`: completion toggle, editable text,
/// and (for "Schedule It") a trailing optional date column.
struct ListRow: View {
    @Bindable var item: TodoItem
    var showsDateColumn: Bool
    var onCommit: () -> Void = {}

    @State private var isShowingDatePicker = false
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        HStack(spacing: 10) {
            Button {
                item.isCompleted.toggle()
                onCommit()
            } label: {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
            }
            .buttonStyle(.plain)

            TextField("", text: $item.text, onCommit: onCommit)
                .textFieldStyle(.plain)
                .focused($isTextFieldFocused)
                .strikethrough(item.isCompleted, color: .secondary)
                .foregroundStyle(item.isCompleted ? .secondary : .primary)

            if showsDateColumn {
                dateColumn
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var dateColumn: some View {
        if let dueDate = item.dueDate {
            HStack(spacing: 4) {
                DatePicker(
                    "",
                    selection: Binding(
                        get: { dueDate },
                        set: { newValue in
                            item.dueDate = newValue
                            onCommit()
                        }
                    ),
                    displayedComponents: .date
                )
                .labelsHidden()
                .datePickerStyle(.compact)

                Button {
                    item.dueDate = nil
                    onCommit()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .help("Clear date")
            }
        } else {
            Button {
                item.dueDate = .now
                onCommit()
            } label: {
                Text("No date")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
        }
    }
}
