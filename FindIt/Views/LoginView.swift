
import SwiftUI

struct LoginView: View {

    @StateObject private var viewModel = AuthViewModel()

    var body: some View {

        ZStack {

            FindItTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    FindItLogo(
                        showTagline: false
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 10)

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Welcome Back!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(FindItTheme.navy)

                        Text("Log in to continue using FindIt.")
                            .font(.system(size: 15))
                            .foregroundColor(
                                FindItTheme.secondaryText
                            )
                    }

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

                    Button {
                        viewModel.forgotPassword()
                    } label: {

                        Text("Forgot Password?")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(FindItTheme.teal)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }

                    Button {
                        viewModel.login()
                    } label: {

                        PrimaryButtonLabel(
                            title: "Log In",
                            isLoading: viewModel.isLoading
                        )
                    }
                    .disabled(viewModel.isLoading)

                    HStack {

                        Text("Don't have an account?")
                            .foregroundColor(
                                FindItTheme.secondaryText
                            )

                        NavigationLink(
                            destination: RegisterView()
                        ) {

                            Text("Register")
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
        .navigationTitle("Login")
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
