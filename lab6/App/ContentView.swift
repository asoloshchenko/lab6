import SwiftUI

struct ContentView: View {
    @State private var network = NetworkMonitor()

    var body: some View {
        NavigationStack {
            ClassListScreen()
        }
        .environment(network)
    }
}

#Preview {
    ContentView()
}
