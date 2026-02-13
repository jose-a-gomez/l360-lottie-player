import SwiftUI

@main
struct LottieDebuggerApp: App {
    @StateObject private var viewModel = LottieViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
