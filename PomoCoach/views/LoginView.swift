import SwiftUI

struct LoginView: View {

    @EnvironmentObject var appState: AppState

    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 24) {

            Spacer()

            // MARK: - Logo
            Image("appLogo")   // Make sure this exists in Assets
                .resizable()
                .scaledToFit()
                .frame(width: 110, height: 110)
                .shadow(radius: 6)

            Text("pomoCoach")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Focus smarter, not longer")
                .foregroundColor(.gray)

            VStack(spacing: 16) {
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)

                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.top, 12)

            Button {
                login()
            } label: {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(email.isEmpty || password.isEmpty)

            Spacer()
        }
        .padding()
    }

    private func login() {
        isLoading = true

        // 🔒 Fake login (hackathon-safe)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            appState.userEmail = email
            appState.isLoggedIn = true
            isLoading = false
        }
    }
}
