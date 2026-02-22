//
//  SubjectPieChart.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct SubjectPieChart: View {

    let subjects: [(String, Double, Color)] = [
        ("Data Structures", 35, .blue),
        ("Machine Learning", 30, .purple),
        ("Algorithms", 20, .green),
        ("Web Development", 15, .orange)
    ]

    var body: some View {
        VStack(spacing: 16) {

            ZStack {
                ForEach(0..<subjects.count, id: \.self) { index in
                    PieSlice(
                        startAngle: angle(at: index),
                        endAngle: angle(at: index + 1),
                        color: subjects[index].2
                    )
                }
            }
            .frame(width: 180, height: 180)

            // Legend
            VStack(spacing: 8) {
                ForEach(subjects, id: \.0) { subject in
                    HStack {
                        Circle()
                            .fill(subject.2)
                            .frame(width: 8, height: 8)

                        Text(subject.0)
                            .font(.caption)

                        Spacer()

                        Text("\(Int(subject.1))%")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }

    func angle(at index: Int) -> Angle {
        let total = subjects.reduce(0) { $0 + $1.1 }
        let value = subjects.prefix(index).reduce(0) { $0 + $1.1 }
        return .degrees(value / total * 360 - 90)
    }
}

struct PieSlice: View {
    let startAngle: Angle
    let endAngle: Angle
    let color: Color

    var body: some View {
        Path { path in
            let center = CGPoint(x: 90, y: 90)
            path.move(to: center)
            path.addArc(
                center: center,
                radius: 90,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: false
            )
        }
        .fill(color)
    }
}

