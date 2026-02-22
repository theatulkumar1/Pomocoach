//
//  FocusSessionViewModel.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import Foundation
import Combine

class FocusSessionViewModel: ObservableObject {

    @Published var remainingTime = 25 * 60
    @Published var isRunning = false
    @Published var risk = "Checking..."
    @Published var nudge = ""

    private var timer: Timer?

    func start() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if self.remainingTime > 0 {
                self.remainingTime -= 1
            } else {
                self.stop()
            }
        }
    }

    func stop() {
        isRunning = false
        timer?.invalidate()
    }

    func fetchMockRisk() {
        risk = ["High", "Low"].randomElement()!
    }

    func fetchMockNudge() {
        nudge = "Just 5 more minutes 💪"
    }
}

