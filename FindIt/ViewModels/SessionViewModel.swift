
import Foundation
import Combine
import FirebaseAuth

final class SessionViewModel: ObservableObject {

    @Published var isAuthenticated: Bool =
        Auth.auth().currentUser != nil

    private var authListener:
        AuthStateDidChangeListenerHandle?

    init() {

        authListener = Auth.auth().addStateDidChangeListener {
            [weak self] _, user in

            DispatchQueue.main.async {
                self?.isAuthenticated = user != nil
            }
        }
    }

    deinit {

        if let authListener = authListener {
            Auth.auth().removeStateDidChangeListener(authListener)
        }
    }
}
