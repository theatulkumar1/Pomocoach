import SwiftUI

struct UpcomingSessionRow: View {

    let time: String
    let title: String
    let subtitle: String
    @State private var pressed = false

    var body: some View {
        HStack(spacing: 16) {

            Text(time)
                .font(.headline)
                .frame(width: 60)
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .fontWeight(.medium)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .scaleEffect(pressed ? 0.97 : 1.0)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.15)) {
                pressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                pressed = false
            }
        }
    }
}
