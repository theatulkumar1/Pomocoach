//
//  EditGoalView.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct EditGoalView: View {

    @Environment(\.dismiss) var dismiss
    @State private var goal: Goal
    let onSave: (Goal) -> Void

    init(goal: Goal, onSave: @escaping (Goal) -> Void) {
        _goal = State(initialValue: goal)
        self.onSave = onSave
    }

    var body: some View {
        NavigationView {
            Form {

                Section(header: Text("Goal Details")) {
                    TextField("Title", text: $goal.title)
                    TextField("Description", text: $goal.description)
                    TextField("Hours", value: $goal.hours, format: .number)
                }

                Section(header: Text("Priority")) {
                    Picker("Priority", selection: $goal.priority) {
                        Text("High").tag(Goal.Priority.high)
                        Text("Medium").tag(Goal.Priority.medium)
                        Text("Low").tag(Goal.Priority.low)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Edit Goal")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave(goal)
                        dismiss()
                    }
                }
            }
        }
    }
}

