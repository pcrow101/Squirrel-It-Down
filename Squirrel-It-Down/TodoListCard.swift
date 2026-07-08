//
//  TodoListCard.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import SwiftUI
import SwiftData

/// One pastel-colored quadrant card containing a title and an editable,
/// reorderable, deletable list of `TodoItem`s for a given `ListType`.
struct TodoListCard: View {
    let listType: ListType

    @Environment(\.modelContext) private var modelContext
    @Query private var items: [TodoItem]
    @State private var newItemText: String = ""

    init(listType: ListType) {
        self.listType = listType
        let rawValue = listType.rawValue
        _items = Query(
            filter: #Predicate<TodoItem> { $0.listTypeRawValue == rawValue },
            sort: [SortDescriptor(\TodoItem.sortOrder)]
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(listType.title)
                .font(.headline)
                .padding(.horizontal, 14)
                .padding(.top, 12)

            List {
                ForEach(items) { item in
                    ListRow(item: item, showsDateColumn: listType.showsDateColumn, onCommit: save)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                delete(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                delete(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
                .onMove(perform: move)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.clear)

            addItemField
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(listType.color.opacity(0.55))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(listType.color.opacity(0.9), lineWidth: 1)
        )
    }

    private var addItemField: some View {
        HStack {
            Image(systemName: "plus.circle")
                .foregroundStyle(.secondary)
            TextField("Add item…", text: $newItemText)
                .textFieldStyle(.plain)
                .onSubmit(addItem)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
    }

    private func addItem() {
        let trimmed = newItemText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let nextSortOrder = (items.map(\.sortOrder).max() ?? -1) + 1
        let item = TodoItem(text: trimmed, listType: listType, sortOrder: nextSortOrder)
        modelContext.insert(item)
        newItemText = ""
        save()
    }

    private func delete(_ item: TodoItem) {
        modelContext.delete(item)
        save()
    }

    private func move(from source: IndexSet, to destination: Int) {
        var reordered = items
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, item) in reordered.enumerated() {
            item.sortOrder = index
        }
        save()
    }

    private func save() {
        try? modelContext.save()
    }
}
