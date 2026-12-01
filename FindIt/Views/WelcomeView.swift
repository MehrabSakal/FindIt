
import SwiftUI

struct WelcomeView: View {

    var body: some View {

        ZStack {

            FindItTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 28) {

                    Spacer(minLength: 40)

                    FindItLogo()

                    Image(systemName: "shippingbox.and.arrow.backward")
                        .font(.system(size: 90))
                        .foregroundColor(FindItTheme.teal)
                        .padding(.vertical, 20)

                    Text("Lost Something?")
                        .font(.system(size: 27, weight: .bold))
                        .foregroundColor(FindItTheme.navy)

                    Text(
                        "FindIt connects people who have lost "
                        + "items with those who have found them."
                    )
                    .font(.system(size: 15))
                    .foregroundColor(FindItTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                    VStack(spacing: 14) {

                        NavigationLink(
                            destination: LoginView()
                        ) {
                            PrimaryButtonLabel(title: "Log In")
                        }

                        NavigationLink(
                            destination: RegisterView()
                        ) {
                            SecondaryButtonLabel(
                                title: "Create Account"
                            )
                        }
                    }
                    .padding(.top, 15)

                    Spacer(minLength: 30)
                }
                .padding(24)
            }
        }
        .navigationBarHidden(true)
    }
}
