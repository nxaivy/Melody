import SwiftUI

struct DiscoverView: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 22) {
                Text("Discover").font(.system(size: 30, weight: .bold)).tracking(-0.8)
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(AppTheme.secondary)
                    Text("Search people and interests").foregroundStyle(AppTheme.secondary)
                    Spacer()
                }
                .padding(15)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))
                Text("Explore").font(.system(size: 19, weight: .semibold))
                ForEach(["Art & design", "Gaming", "Music", "Technology", "Books & film"], id: \.self) { item in
                    HStack {
                        Text(item).font(.system(size: 16, weight: .medium))
                        Spacer()
                        Image(systemName: "arrow.up.right").foregroundStyle(AppTheme.secondary)
                    }
                    .padding(.vertical, 13)
                    Rectangle().fill(AppTheme.separator).frame(height: 1)
                }
                Spacer()
            }
            .padding(20)
            .background(AppTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct CreateView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Image(systemName: "plus.square")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(AppTheme.secondary)
                Text("Create a post")
                    .font(.system(size: 22, weight: .semibold))
                Text("Share a thought, a photo, or something you found.")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(30)
            .background(AppTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct InboxView: View {
    private let conversations = [
        ("mika", "sent you a message", "2m"),
        ("Friends", "you: see you later", "18m"),
        ("noah", "that sounds good", "1h")
    ]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Inbox").font(.system(size: 30, weight: .bold)).tracking(-0.8)
                ForEach(conversations, id: \.0) { item in
                    HStack(spacing: 12) {
                        Circle().fill(AppTheme.elevated).frame(width: 48, height: 48)
                            .overlay(Image(systemName: "person.fill").foregroundStyle(AppTheme.secondary))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.0).font(.system(size: 15, weight: .semibold))
                            Text(item.1).font(.system(size: 13)).foregroundStyle(AppTheme.secondary)
                        }
                        Spacer()
                        Text(item.2).font(.system(size: 11)).foregroundStyle(AppTheme.secondary)
                    }
                    .padding(.vertical, 8)
                    Rectangle().fill(AppTheme.separator).frame(height: 1)
                }
                Spacer()
            }
            .padding(20)
            .background(AppTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    Text("Profile").font(.system(size: 30, weight: .bold)).tracking(-0.8)
                    Spacer()
                    Button("Sign out") {
                        Task { await model.signOut() }
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppTheme.secondary)
                }
                HStack(spacing: 14) {
                    Circle().fill(AppTheme.elevated).frame(width: 68, height: 68)
                        .overlay(Image(systemName: "person.fill").font(.system(size: 25)).foregroundStyle(AppTheme.secondary))
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Your profile").font(.system(size: 19, weight: .semibold))
                        Text(model.currentEmail).font(.system(size: 13)).foregroundStyle(AppTheme.secondary)
                    }
                }
                Rectangle().fill(AppTheme.separator).frame(height: 1)
                Text("Your posts will appear here.")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.secondary)
                Spacer()
            }
            .padding(20)
            .background(AppTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
