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
    var focusedItemID: FocusState<UUID?>.Binding

    @State private var isShowingDatePicker = false
    @AppStorage(TaskFontSize.storageKey) private var taskFontSizeRawValue: String = TaskFontSize.medium.rawValue

    private var taskFontSize: TaskFontSize {
        TaskFontSize(rawValue: taskFontSizeRawValue) ?? .medium
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Button {
                item.isCompleted.toggle()
                onCommit()
            } label: {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
            }
            .buttonStyle(.plain)
            .padding(.top, 1)

            TextField("", text: $item.text, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.system(size: taskFontSize.pointSize))
                .lineLimit(1...6)
                .focused(focusedItemID, equals: item.id)
                .strikethrough(item.isCompleted, color: .secondary)
                .foregroundStyle(item.isCompleted ? .secondary : .primary)
                .onChange(of: item.text) {
                    onCommit()
                }

            if showsDateColumn {
                dateColumn
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var dateColumn: some View {
        if let dueDate = item.dueDate {
            HStack(spacing: 2) {
                Button {
                    isShowingDatePicker = true
                } label: {
                    Text(dueDate, format: .dateTime.month(.abbreviated).day())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize()
                }
                .buttonStyle(.plain)
                .popover(isPresented: $isShowingDatePicker) {
                    DatePicker(
                        "Due date",
                        selection: Binding(
                            get: { dueDate },
                            set: { newValue in
                                item.dueDate = newValue
                                onCommit()
                            }
                        ),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .padding(8)
                }

                Button {
                    item.dueDate = nil
                    onCommit()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption2)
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
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
        }
    }
}
