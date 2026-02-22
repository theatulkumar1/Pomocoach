//
//  File.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import Foundation
import Combine

class DayPlanViewModel: ObservableObject {
    @Published var blocks: [PomodoroBlock] = [
        PomodoroBlock(task: "DSA", start: "7:00 PM", end: "7:25 PM", duration: 25),
        PomodoroBlock(task: "Coding", start: "7:30 PM", end: "7:55 PM", duration: 25),
        PomodoroBlock(task: "Reading", start: "8:00 PM", end: "8:25 PM", duration: 25)
    ]
}

