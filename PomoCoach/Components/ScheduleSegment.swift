//
//  ScheduleSegment.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct ScheduleSegment: View {

    @Binding var selected: String
    let tabs = ["Today", "This Week"]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(tabs, id: \.self) { tab in
                Button {
                    withAnimation {
                        selected = tab
                    }
                } label: {
                    Text(tab)
                        .font(.subheadline)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(selected == tab ? Color(.systemGray5) : Color.clear)
                        .cornerRadius(20)
                }
            }
        }
    }
}
