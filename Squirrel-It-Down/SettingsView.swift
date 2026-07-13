//
//  SettingsView.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 13/07/2026.
//

import SwiftUI

/// The app's Settings window (Cmd+,), letting the user choose how the
/// four sections are arranged: a 2×2 grid or a single stacked column.
struct SettingsView: View {
    @AppStorage(LayoutStyle.storageKey) private var layoutStyleRawValue: String = LayoutStyle.grid.rawValue
    @AppStorage(TaskFontSize.storageKey) private var taskFontSizeRawValue: String = TaskFontSize.medium.rawValue

    var body: some View {
        Form {
            Picker("Section layout", selection: $layoutStyleRawValue) {
                ForEach(LayoutStyle.allCases) { style in
                    Text(style.label).tag(style.rawValue)
                }
            }
            .pickerStyle(.radioGroup)

            Picker("Task text size", selection: $taskFontSizeRawValue) {
                ForEach(TaskFontSize.allCases) { size in
                    Text(size.label).tag(size.rawValue)
                }
            }
            .pickerStyle(.radioGroup)
        }
        .padding(20)
        .frame(width: 320)
    }
}

#Preview {
    SettingsView()
}
