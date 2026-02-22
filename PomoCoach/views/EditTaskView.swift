import SwiftUI

struct EditTaskView: View {

    @Environment(\.dismiss) var dismiss

    @State private var task: ScheduleTask
    let onSave: (ScheduleTask) -> Void

    // Custom initializer (IMPORTANT)
    init(task: ScheduleTask, onSave: @escaping (ScheduleTask) -> Void) {
        _task = State(initialValue: task)
        self.onSave = onSave
    }

    var body: some View {
        NavigationView {
            Form {

                Section(header: Text("Task Details")) {
                    TextField("Task Title", text: $task.title)

                    TextField("Start Time (e.g. 09:00)", text: $task.startTime)

                    TextField("Duration (minutes)", value: $task.duration, format: .number)
                        .keyboardType(.numberPad)
                }

                Section(header: Text("Category")) {
                    Picker("Type", selection: $task.category) {
                        ForEach(ScheduleTask.Category.allCases, id: \.self) {
                            Text($0.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Toggle("Mark as Completed", isOn: $task.isCompleted)
                }
            }
            .navigationTitle("Edit Task")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave(task)   // 🔥 Update parent state
                        dismiss()
                    }
                }
            }
        }
    }
}
