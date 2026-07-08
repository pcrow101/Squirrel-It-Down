//
//  ContentView.swift
//  Squirrel-It-Down
//
//  Created by paul crow on 07/07/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                TodoListCard(listType: .doItFirst)
                TodoListCard(listType: .scheduleIt)
            }
            HStack(spacing: 16) {
                TodoListCard(listType: .doItAfter)
                TodoListCard(listType: .waitAndSee)
            }
        }
        .padding(16)
        .frame(minWidth: 800, minHeight: 600)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TodoItem.self, inMemory: true)
}
