//
//  PomodoroBlock.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import Foundation

struct PomodoroBlock: Identifiable {
    let id = UUID()
    let task: String
    let start: String
    let end: String
    let duration: Int
}

