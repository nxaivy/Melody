import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        Text("Home")
                            .font(.system(size: 30, weight: .bold))
                            .tracking(-0.8)
                        Spacer()
                        Button {} label: {
                            Image(systemName: "bell")
                                .font(.system(size: 18, weight: .medium))
                                .frame(width: 42, height: 42)
                                .background(AppTheme.surface, in: Circle())
                        }
                        .tint(AppTheme.primary)
                    }

                    HStack(spacing: 10) {
                        Circle().fill(AppTheme.elevated).frame(width: 38, height: 38)
                            .overlay(Image(systemName: "person.fill").foregroundStyle(AppTheme.secondary))
                        Text("Share something...")
                            .font(.system(size: 14))
                            .foregroundStyle(AppTheme.secondary)
                        Spacer()
                        Image(systemName: "photo").foregroundStyle(AppTheme.secondary)
                    }
                    .padding(12)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("Your feed").font(.system(size: 19, weight: .semibold))
                            Spacer()
                            Text("Latest").font(.system(size: 13, weight: .medium)).foregroundStyle(AppTheme.secondary)
                        }

                        FeedPost(
                            name: "mika",
                            handle: "@mika.jpg",
                            time: "12 min",
                            text: "finally got this working. took way longer than it should've",
                            symbol: "laptopcomputer",
                            likes: "24",
                            replies: "6"
                        )
                        FeedPost(
                            name: "noah",
                            handle: "@noah",
                            time: "38 min",
                            text: "what has everyone been listening to lately?",
                            symbol: "music.note",
                            likes: "18",
                            replies: "11"
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 30)
            }
            .background(AppTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct FeedPost: View {
    let name: String
    let handle: String
    let time: String
    let text: String
    let symbol: String
    let likes: String
    let replies: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Circle()
                    .fill(AppTheme.elevated)
                    .frame(width: 42, height: 42)
                    .overlay(Image(systemName: "person.fill").foregroundStyle(AppTheme.secondary))
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(.system(size: 14, weight: .semibold))
                    Text("\(handle) · \(time)").font(.system(size: 12)).foregroundStyle(AppTheme.secondary)
                }
                Spacer()
                Image(systemName: "ellipsis").foregroundStyle(AppTheme.secondary)
            }

            Text(text)
                .font(.system(size: 15))
                .lineSpacing(3)

            RoundedRectangle(cornerRadius: 15)
                .fill(AppTheme.surface)
                .frame(height: 154)
                .overlay {
                    Image(systemName: symbol)
                        .font(.system(size: 38, weight: .light))
                        .foregroundStyle(AppTheme.secondary.opacity(0.7))
                }

            HStack(spacing: 22) {
                Label(likes, systemImage: "heart")
                Label(replies, systemImage: "bubble.right")
                Spacer()
                Image(systemName: "bookmark")
            }
            .font(.system(size: 13))
            .foregroundStyle(AppTheme.secondary)
        }
        .padding(.vertical, 18)
        .overlay(alignment: .bottom) { Rectangle().fill(AppTheme.separator).frame(height: 1) }
    }
}
