import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ShelfView()
                .tabItem {
                    Label("Shelf", systemImage: "film.stack.fill")
                }

            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
        }
        .tint(Theme.amber)
        .preferredColorScheme(.dark)
    }
}
