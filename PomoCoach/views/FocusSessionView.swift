//
//  FocusSessionView.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import SwiftUI
import Combine
struct FocusSessionView: View {

    let block: PomodoroBlock
    @StateObject private var vm = FocusSessionViewModel()
    @State private var showSummary = false

    var body: some View {
        VStack(spacing: 24) {

            Text(block.task)
                .font(.title)

            Text(timeString(vm.remainingTime))
                .font(.largeTitle)
                .monospacedDigit()

            Text("Procrastination Risk: \(vm.risk)")
                .foregroundColor(vm.risk == "High" ? .red : .green)

            if !vm.nudge.isEmpty {
                Text(vm.nudge)
                    .padding()
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(10)
            }

            HStack {
                Button("Start") {
                    vm.start()
                    vm.fetchMockRisk()
                }
                .buttonStyle(.borderedProminent)

                Button("Nudge") {
                    vm.fetchMockNudge()
                }

                Button("End") {
                    vm.stop()
                    showSummary = true
                }
            }
        }
        .padding()
        .navigationDestination(isPresented: $showSummary) {
            SessionSummaryView()
        }
    }

    func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

