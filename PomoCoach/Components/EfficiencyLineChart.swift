import SwiftUI

struct EfficiencyLineChart: View {

    let data: [CGFloat] = [75, 82, 88, 92]
    let weeks = ["Week 1", "Week 2", "Week 3", "Week 4"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Efficiency Trend")
                .font(.headline)

            Text("Your productivity is improving!")
                .font(.caption)
                .foregroundColor(.gray)

            HStack {

                // MARK: - Y Axis
                VStack {
                    ForEach([100, 75, 50, 25, 0], id: \.self) { value in
                        Text("\(value)%")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        Spacer()
                    }
                }
                .frame(width: 35)

                // MARK: - Chart Area
                VStack {

                    GeometryReader { geo in
                        ZStack {

                            // Y-axis grid lines
                            ForEach([0, 25, 50, 75, 100], id: \.self) { value in
                                let y = geo.size.height - (geo.size.height * CGFloat(value) / 100)
                                Path { path in
                                    path.move(to: CGPoint(x: 0, y: y))
                                    path.addLine(to: CGPoint(x: geo.size.width, y: y))
                                }
                                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                            }

                            // MARK: - Line Path
                            Path { path in
                                for index in data.indices {
                                    let x = geo.size.width / CGFloat(data.count - 1) * CGFloat(index)
                                    let y = geo.size.height - (geo.size.height * data[index] / 100)

                                    if index == 0 {
                                        path.move(to: CGPoint(x: x, y: y))
                                    } else {
                                        path.addLine(to: CGPoint(x: x, y: y))
                                    }
                                }
                            }
                            .stroke(Color.green, lineWidth: 3)

                            // MARK: - Data Points
                            ForEach(data.indices, id: \.self) { index in
                                let x = geo.size.width / CGFloat(data.count - 1) * CGFloat(index)
                                let y = geo.size.height - (geo.size.height * data[index] / 100)

                                Circle()
                                    .fill(Color.green)
                                    .frame(width: 8, height: 8)
                                    .position(x: x, y: y)
                            }
                        }
                    }
                    .frame(height: 160)

                    // MARK: - X Axis
                    HStack {
                        ForEach(weeks, id: \.self) { week in
                            Text(week)
                                .font(.caption2)
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}
