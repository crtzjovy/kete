import SwiftUI

struct RootView: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var library: Library

    var body: some View {
        Group {
            if session.signedIn {
                MainTabs()
            } else {
                AuthView()
            }
        }
        .background(Theme.bg)
        .onChange(of: session.token) { newValue in
            if newValue.isEmpty { library.clear() }
        }
    }
}

struct MainTabs: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var library: Library
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            BrowseView()
                .tabItem { Label("Home", systemImage: "house.fill") }
            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
            MyListView()
                .tabItem { Label("My List", systemImage: "plus.rectangle.on.rectangle") }
            AccountView()
                .tabItem { Label("Account", systemImage: "person.crop.circle") }
        }
        .task {
            await library.load(session)
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                Task { await library.load(session) }
            }
        }
    }
}
