import Foundation
import Combine
import FirebaseAuth

// Handles Register / Login / Logout with Firebase Authentication.
@MainActor
class AuthViewModel: ObservableObject {
    @Published var user: User?
    @Published var errorMessage: String?
    @Published var isWorking = false

    private var listener: AuthStateDidChangeListenerHandle?

    var isLoggedIn: Bool { user != nil }
    var uid: String? { user?.uid }
    var email: String? { user?.email }

    init() {
        user = Auth.auth().currentUser
        // Firebase tells us whenever the user logs in or out
        listener = Auth.auth().addStateDidChangeListener { [weak self] _, newUser in
            self?.user = newUser
        }
    }

    func signIn(email: String, password: String) async {
        isWorking = true
        errorMessage = nil
        do {
            _ = try await Auth.auth().signIn(withEmail: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
        isWorking = false
    }

    func register(email: String, password: String) async {
        isWorking = true
        errorMessage = nil
        do {
            _ = try await Auth.auth().createUser(withEmail: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
        isWorking = false
    }

    func signOut() {
        try? Auth.auth().signOut()
    }
}
