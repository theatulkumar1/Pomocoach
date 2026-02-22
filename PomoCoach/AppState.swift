import SwiftUI
import Combine   // 🔥 REQUIRED

final class AppState: ObservableObject {

    @Published var isLoggedIn: Bool = false
    @Published var userEmail: String? = nil

    @AppStorage("profileName") var profileName: String = "User"
    @AppStorage("profileRole") var profileRole: String = "Student"
    @AppStorage("profileBranch") var profileBranch: String = ""

    var displayName: String {
        guard let email = userEmail else { return "User" }
        let namePart = email.components(separatedBy: "@").first ?? "User"
        return namePart.capitalized
    }
}
