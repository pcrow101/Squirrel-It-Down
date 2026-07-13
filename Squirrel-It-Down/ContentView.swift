//
//  ContentView.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage(LayoutStyle.storageKey) private var layoutStyleRawValue: String = LayoutStyle.grid.rawValue
    @AppStorage(TaskFontSize.storageKey) private var taskFontSizeRawValue: String = TaskFontSize.medium.rawValue

    private var layoutStyle: LayoutStyle {
        LayoutStyle(rawValue: layoutStyleRawValue) ?? .grid
    }

    private var taskFontSize: TaskFontSize {
        TaskFontSize(rawValue: taskFontSizeRawValue) ?? .medium
    }

    var body: some View {
        Group {
            switch layoutStyle {
            case .grid:
                gridLayout
            case .singleColumn:
                singleColumnLayout
            }
        }
        .padding(16)
        .frame(minWidth: 320)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Picker("Layout", selection: $layoutStyleRawValue) {
                    ForEach(LayoutStyle.allCases) { style in
                        Label(style.label, systemImage: style.iconName)
                            .tag(style.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            ToolbarItem(placement: .automatic) {
                HStack(spacing: 2) {
                    Button {
                        taskFontSizeRawValue = taskFontSize.smaller.rawValue
                    } label: {
                        Image(systemName: "textformat.size.smaller")
                    }
                    .disabled(taskFontSize.isSmallest)
                    .help("Decrease task text size")

                    Button {
                        taskFontSizeRawValue = taskFontSize.larger.rawValue
                    } label: {
                        Image(systemName: "textformat.size.larger")
                    }
                    .disabled(taskFontSize.isLargest)
                    .help("Increase task text size")
                }
            }
        }
    }

    private var gridLayout: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                TodoListCard(listType: .doItFirst)
                TodoListCard(listType: .scheduleIt)
            }
            HStack(alignment: .top, spacing: 16) {
                TodoListCard(listType: .doItAfter)
                TodoListCard(listType: .waitAndSee)
            }
        }
    }

    /// Single-column arrangement, top to bottom: Do It First, Do It After,
    /// Schedule It, Wait and See. Each card grows and shrinks to fit its
    /// own tasks rather than sharing a fixed height.
    private var singleColumnLayout: some View {
        VStack(spacing: 16) {
            TodoListCard(listType: .doItFirst)
            TodoListCard(listType: .doItAfter)
            TodoListCard(listType: .scheduleIt)
            TodoListCard(listType: .waitAndSee)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TodoItem.self, inMemory: true)
}
