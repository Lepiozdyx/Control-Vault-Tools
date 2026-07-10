import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        MainTabView()
            .modelContainer(AppDataContainer.shared.container)
    }
}

#Preview {
    ContentView()
}
