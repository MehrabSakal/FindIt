
import SwiftUI

struct FindItLogo: View {

    var isLight: Bool = false
    var showTagline: Bool = true

    var body: some View {
        VStack(spacing: 12) {

            ZStack {
                Circle()
                    .fill(FindItTheme.teal)
                    .frame(width: 75, height: 75)

                Image(systemName: "magnifyingglass")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
            }

            Text("FindIt")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(
                    isLight ? .white : FindItTheme.navy
                )

            if showTagline {
                Text("Lost something? Find it here.")
                    .font(.system(size: 14))
                    .foregroundColor(
                        isLight ? .white.opacity(0.8) :
                            FindItTheme.secondaryText
                    )
            }
        }
    }
}

struct PrimaryButtonLabel: View {

    let title: String
    var isLoading: Bool = false

    var body: some View {
        HStack {
            Spacer()

            if isLoading {
                ProgressView()
                    .tint(.white)
            } else {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }

            Spacer()
        }
        .frame(height: FindItTheme.buttonHeight)
        .foregroundColor(.white)
        .background(FindItTheme.teal)
        .cornerRadius(FindItTheme.cornerRadius)
    }
}

struct SecondaryButtonLabel: View {

    let title: String

    var body: some View {
        HStack {
            Spacer()

            Text(title)
                .font(.system(size: 16, weight: .semibold))

            Spacer()
        }
        .frame(height: FindItTheme.buttonHeight)
        .foregroundColor(FindItTheme.navy)
        .background(FindItTheme.teal)
        .cornerRadius(FindItTheme.cornerRadius)
    }
}

struct AppTextField: View {

    let title: String
    let icon: String

    @Binding var text: String

    var isEmail: Bool = false

    var capitalization: TextInputAutocapitalization = .never

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(FindItTheme.navy)

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .foregroundColor(FindItTheme.teal)
                    .frame(width: 22)

                TextField(title, text: $text)
                    .font(.system(size: 15))
                    .textInputAutocapitalization(capitalization)
                    .autocorrectionDisabled(isEmail)
                    .keyboardType(
                        isEmail ? .emailAddress : .default
                    )
            }
            .padding(16)
            .background(.white)
            .overlay(
                RoundedRectangle(
                    cornerRadius: FindItTheme.cornerRadius
                )
                .stroke(
                    FindItTheme.secondaryText.opacity(0.2),
                    lineWidth: 1
                )
            )
            .cornerRadius(FindItTheme.cornerRadius)
        }
    }
}

struct AppSecureField: View {

    let title: String

    @Binding var text: String

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(FindItTheme.navy)

            HStack(spacing: 12) {

                Image(systemName: "lock")
                    .foregroundColor(FindItTheme.teal)
                    .frame(width: 22)

                SecureField(title, text: $text)
                    .font(.system(size: 15))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .padding(16)
            .background(.white)
            .overlay(
                RoundedRectangle(
                    cornerRadius: FindItTheme.cornerRadius
                )
                .stroke(
                    FindItTheme.secondaryText.opacity(0.2),
                    lineWidth: 1
                )
            )
            .cornerRadius(FindItTheme.cornerRadius)
        }
    }
}
