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
    @FocusState private var focusedItemID: UUID?
    @AppStorage(TaskFontSize.storageKey) private var taskFontSizeRawValue: String = TaskFontSize.medium.rawValue

    private var taskFontSize: TaskFontSize {
        TaskFontSize(rawValue: taskFontSizeRawValue) ?? .medium
    }

    /// Estimated height needed to show every row without internal scrolling,
    /// so the card grows and shrinks to fit its tasks. Roughly accounts for
    /// wrapped/multi-line task text via explicit newline counts.
    private var listContentHeight: CGFloat {
        let rowHeight = taskFontSize.pointSize + 26
        let lineCounts = items.map { max(1, $0.text.components(separatedBy: "\n").count) }
        let totalLines = max(lineCounts.reduce(0, +), 1)
        return CGFloat(totalLines) * rowHeight + 16
    }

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
            HStack {
                Text(listType.title)
                    .font(.custom("Optima-Bold", size: 18, relativeTo: .headline))

                Spacer()

                Button {
                    addItem()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Add a new task")
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)

            List {
                ForEach(items) { item in
                    ListRow(
                        item: item,
                        showsDateColumn: listType.showsDateColumn,
                        onCommit: save,
                        focusedItemID: $focusedItemID
                    )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .draggable(item.id.uuidString)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                delete(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .contextMenu {
                            Menu("Move to") {
                                ForEach(ListType.allCases.filter { $0 != listType }) { destination in
                                    Button(destination.title) {
                                        move(item, to: destination)
                                    }
                                }
                            }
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
            .frame(height: listContentHeight)
            .dropDestination(for: String.self) { droppedIDs, _ in
                for idString in droppedIDs {
                    moveItem(withID: idString)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(listType.color.opacity(0.55))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(listType.color.opacity(0.9), lineWidth: 1)
        )
    }

    private func addItem() {
        let nextSortOrder = (items.map(\.sortOrder).max() ?? -1) + 1
        let item = TodoItem(text: "", listType: listType, sortOrder: nextSortOrder)
        modelContext.insert(item)
        save()
        DispatchQueue.main.async {
            focusedItemID = item.id
        }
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

    /// Moves an item into this list's destination list (used by the
    /// "Move to" context menu), appending it to the end.
    private func move(_ item: TodoItem, to destination: ListType) {
        guard destination != item.listType else { return }
        item.listType = destination
        item.sortOrder = nextSortOrder(for: destination)
        save()
    }

    /// Looks up a `TodoItem` by its `id` string (as dragged via `.draggable`)
    /// and moves it into this card's list, appending it to the end.
    private func moveItem(withID idString: String) {
        guard let uuid = UUID(uuidString: idString) else { return }
        let descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate<TodoItem> { $0.id == uuid }
        )
        guard let item = try? modelContext.fetch(descriptor).first else { return }
        move(item, to: listType)
    }

    /// The next available sort order for appending an item to the end of
    /// the given list type's items.
    private func nextSortOrder(for destination: ListType) -> Int {
        let rawValue = destination.rawValue
        let descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate<TodoItem> { $0.listTypeRawValue == rawValue }
        )
        let destinationItems = (try? modelContext.fetch(descriptor)) ?? []
        return (destinationItems.map(\.sortOrder).max() ?? -1) + 1
    }

    private func save() {
        try? modelContext.save()
    }
}
