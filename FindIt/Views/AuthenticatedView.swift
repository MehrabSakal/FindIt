
import SwiftUI
import FirebaseAuth

struct AuthenticatedView: View {

    @State private var showLogoutError = false
    @State private var logoutErrorMessage = ""

    private var currentUser: User? {
        Auth.auth().currentUser
    }

    var body: some View {

        NavigationStack {

            ZStack {

                FindItTheme.background
                    .ignoresSafeArea()

                VStack(spacing: 25) {

                    FindItLogo()

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 65))
                        .foregroundColor(FindItTheme.success)

                    Text("Authentication Successful!")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundColor(FindItTheme.navy)
                        .multilineTextAlignment(.center)

                    Text(
                        "Welcome, "
                        + (currentUser?.displayName ?? "FindIt User")
                    )
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(FindItTheme.navy)

                    Text(currentUser?.email ?? "")
                        .font(.system(size: 14))
                        .foregroundColor(
                            FindItTheme.secondaryText
                        )

                    Text("You are now signed in to FindIt.")
                        .font(.system(size: 14))
                        .foregroundColor(
                            FindItTheme.secondaryText
                        )

                    Button {
                        logout()
                    } label: {

                        PrimaryButtonLabel(
                            title: "Log Out"
                        )
                    }
                    .padding(.top, 20)
                }
                .padding(25)
            }
            .navigationTitle("FindIt")
            .navigationBarTitleDisplayMode(.inline)
        }
        .alert(
            "Logout Failed",
            isPresented: $showLogoutError
        ) {

            Button("OK", role: .cancel) { }

        } message: {

            Text(logoutErrorMessage)
        }
    }

    private func logout() {

        do {

            try AuthService.shared.logout()

        } catch {

            logoutErrorMessage = error.localizedDescription
            showLogoutError = true
        }
    }
}
