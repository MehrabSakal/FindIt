import Foundation
import Combine
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {

    @Published var fullName = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""

    @Published var isLoading = false
    @Published var showAlert = false
    @Published var alertTitle = ""
    @Published var alertMessage = ""

    private let authService = AuthService()

    // MARK: - REGISTER

    func register() {
        let cleanName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !cleanName.isEmpty else {
            showMessage(title: "Registration Error", message: "Please enter your full name.")
            return
        }

        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            showMessage(title: "Registration Error", message: "Please enter a valid email address.")
            return
        }

        guard password.count >= 6 else {
            showMessage(title: "Registration Error", message: "Password must contain at least 6 characters.")
            return
        }

        guard password == confirmPassword else {
            showMessage(title: "Registration Error", message: "Passwords do not match.")
            return
        }

        isLoading = true

        authService.register(
            fullName: cleanName,
            email: cleanEmail,
            password: password
        ) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false

                switch result {
                case .success:
                    self.password = ""
                    self.confirmPassword = ""
                    self.showMessage(
                        title: "Account Created",
                        message: "Your Firebase Authentication account and Firestore user profile were created successfully."
                    )

                case .failure(let error):
                    self.showMessage(
                        title: "Registration Failed",
                        message: error.localizedDescription
                    )
                }
            }
        }
    }

    // MARK: - LOGIN

    func login() {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard cleanEmail.contains("@"), !password.isEmpty else {
            showMessage(title: "Login Error", message: "Enter your email address and password.")
            return
        }

        isLoading = true

        authService.login(email: cleanEmail, password: password) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false

                switch result {
                case .success:
                    self.password = ""
                    self.showMessage(title: "Login Successful", message: "Welcome back to FindIt.")

                case .failure(let error):
                    self.showMessage(title: "Login Failed", message: error.localizedDescription)
                }
            }
        }
    }

    // MARK: - FORGOT PASSWORD

    func forgotPassword() {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            showMessage(title: "Password Reset", message: "Enter a valid email address first.")
            return
        }

        isLoading = true

        authService.resetPassword(email: cleanEmail) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false

                switch result {
                case .success:
                    self.showMessage(
                        title: "Password Reset",
                        message: "A password reset email has been sent."
                    )

                case .failure(let error):
                    self.showMessage(title: "Password Reset Failed", message: error.localizedDescription)
                }
            }
        }
    }

    private func showMessage(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}
