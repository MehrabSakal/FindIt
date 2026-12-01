
import SwiftUI

struct RootView: View {

    @StateObject private var session = SessionViewModel()

    var body: some View {

        Group {
            if session.isAuthenticated {
                HomeView()
            } else {
                NavigationStack {
                    WelcomeView()
                }
            }
        }
        .tint(FindItTheme.teal)
    }
}
