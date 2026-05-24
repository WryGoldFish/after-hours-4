import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()

    var body: some View {
        AppRootView()
            .environmentObject(appState)
    }
}

#Preview {
    ContentView()
}

