
import SwiftUI

struct RegisterView: View {

    @StateObject private var viewModel = AuthViewModel()

    var body: some View {

        ZStack {

            FindItTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 22) {

                    FindItLogo(
                        showTagline: false
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 5)

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Create Account")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(FindItTheme.navy)

                        Text("Join the FindIt community.")
                            .font(.system(size: 15))
                            .foregroundColor(
                                FindItTheme.secondaryText
                            )
                    }

                    AppTextField(
                        title: "Full Name",
                        icon: "person",
                        text: $viewModel.fullName,
                        capitalization: .words
                    )

                    AppTextField(
                        title: "Email Address",
                        icon: "envelope",
                        text: $viewModel.email,
                        isEmail: true
                    )

                    AppSecureField(
                        title: "Password",
                        text: $viewModel.password
                    )

                    AppSecureField(
                        title: "Confirm Password",
                        text: $viewModel.confirmPassword
                    )

                    Text("Password must contain at least 8 characters.")
                        .font(.system(size: 12))
                        .foregroundColor(
                            FindItTheme.secondaryText
                        )

                    Button {
                        viewModel.register()
                    } label: {

                        PrimaryButtonLabel(
                            title: "Create Account",
                            isLoading: viewModel.isLoading
                        )
                    }
                    .disabled(viewModel.isLoading)

                    HStack {

                        Text("Already have an account?")
                            .foregroundColor(
                                FindItTheme.secondaryText
                            )

                        NavigationLink(
                            destination: LoginView()
                        ) {

                            Text("Log In")
                                .fontWeight(.semibold)
                                .foregroundColor(FindItTheme.teal)
                        }
                    }
                    .font(.system(size: 14))
                    .frame(maxWidth: .infinity)
                }
                .padding(24)
            }
        }
        .navigationTitle("Registration")
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            viewModel.alertTitle,
            isPresented: $viewModel.showAlert
        ) {

            Button("OK", role: .cancel) { }

        } message: {

            Text(viewModel.alertMessage)
        }
    }
}
