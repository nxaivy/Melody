import SwiftUI

enum AppTab: Hashable {
    case home, discover, create, inbox, profile
}

struct MainTabView: View {
    @State private var selection: AppTab = .home

    var body: some View {
        TabView(selection: $selection) {
            HomeView().tabItem { Label("Home", systemImage: "house") }.tag(AppTab.home)
            DiscoverView().tabItem { Label("Discover", systemImage: "magnifyingglass") }.tag(AppTab.discover)
            CreateView().tabItem { Label("Create", systemImage: "plus.app") }.tag(AppTab.create)
            InboxView().tabItem { Label("Inbox", systemImage: "bubble.left.and.bubble.right") }.tag(AppTab.inbox)
            ProfileView().tabItem { Label("Profile", systemImage: "person.crop.circle") }.tag(AppTab.profile)
        }
        .tint(AppTheme.primary)
        .toolbarBackground(AppTheme.background, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .background(AppTheme.background)
    }
}
