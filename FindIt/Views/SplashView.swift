
import SwiftUI

struct SplashView: View {

    let onFinished: () -> Void

    var body: some View {

        ZStack {

            FindItTheme.navy
                .ignoresSafeArea()

            Circle()
                .fill(FindItTheme.teal.opacity(0.15))
                .frame(width: 280, height: 280)
                .offset(x: 150, y: -300)

            Circle()
                .fill(FindItTheme.teal.opacity(0.10))
                .frame(width: 350, height: 350)
                .offset(x: -150, y: 300)

            VStack(spacing: 30) {

                FindItLogo(
                    isLight: true,
                    showTagline: true
                )

                ProgressView()
                    .tint(.white)
            }
        }
        .task {

            try? await Task.sleep(
                nanoseconds: 1_800_000_000
            )

            onFinished()
        }
        .navigationBarHidden(true)
    }
}
