import SwiftUI
import Combine

struct ScheduleView: View {

    // MARK: - State (Tasks)
    @State private var tasks: [ScheduleTask] = [
        ScheduleTask(
            title: "Data Structures Lecture",
            startTime: "09:00",
            duration: 60,
            category: .classTask,
            isCompleted: false
        ),
        ScheduleTask(
            title: "Focus Session",
            startTime: "10:30",
            duration: 25,
            category: .pomodoro,
            isCompleted: false
        )
    ]

    @State private var showAddTask = false
    @State private var editingTask: ScheduleTask? = nil

    // MARK: - ViewModel (Backend Connection)
    @StateObject private var viewModel = ScheduleViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {

                // MARK: - Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Schedule")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("AI-optimized daily plan")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    Button {
                        showAddTask = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title3)
                    }
                }

                // MARK: - ML Feedback Section
                VStack(spacing: 8) {

                    if viewModel.isLoading {
                        ProgressView("Analyzing task…")
                    }

                    if let risk = viewModel.riskScore {
                        Text("Procrastination Risk: \(Int(risk * 100))%")
                            .fontWeight(.semibold)
                            .foregroundColor(risk > 0.6 ? .red : .green)
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }

                // MARK: - Task List
                ForEach(tasks) { task in
                    VStack(spacing: 8) {

                        ScheduleTaskCard(
                            task: task,
                            onEdit: {
                                editingTask = task
                            },
                            onDelete: {
                                tasks.removeAll { $0.id == task.id }
                            }
                        )

                        // ML Action Button
                        Button {
                            viewModel.predictRisk(for: task)
                        } label: {
                            Text("Check Procrastination Risk")
                                .font(.caption)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                    }
                }

                Spacer(minLength: 110)
            }
            .padding()
        }

        // MARK: - Add Task
        .sheet(isPresented: $showAddTask) {
            AddTaskView { newTask in
                tasks.append(newTask)
            }
        }

        // MARK: - Edit Task
        .sheet(item: $editingTask) { task in
            EditTaskView(task: task) { updatedTask in
                if let index = tasks.firstIndex(where: { $0.id == updatedTask.id }) {
                    tasks[index] = updatedTask
                }
            }
        }
    }
}
