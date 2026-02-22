//
//  DayPlanView.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import SwiftUI

struct DayPlanView: View {

    @StateObject private var vm = DayPlanViewModel()

    var body: some View {
        List(vm.blocks) { block in
            NavigationLink(destination: FocusSessionView(block: block)) {
                VStack(alignment: .leading) {
                    Text(block.task).font(.headline)
                    Text("\(block.start) - \(block.end)")
                        .foregroundColor(.gray)
                }
            }
        }
        .navigationTitle("Today's Plan")
    }
}
