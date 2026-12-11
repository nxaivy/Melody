import Foundation
import Combine
import Supabase

struct MelodyProfile: Codable, Identifiable {
    let id: UUID
    var username: String?
    var displayName: String
    var bio: String
    var avatarPath: String?
    var bannerPath: String?
    var createdAt: Date?
    var updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, username, bio
        case displayName = "display_name"
        case avatarPath = "avatar_path"
        case bannerPath = "banner_path"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    var handle: String {
        username.map { "@\($0)" } ?? "@member"
    }
}

struct MelodyProfileUpdate: Encodable {
    let username: String?
    let displayName: String
    let bio: String

    enum CodingKeys: String, CodingKey {
        case username, bio
        case displayName = "display_name"
    }
}

struct MelodyProfileInsert: Encodable {
    let id: UUID
    let username: String?
    let displayName: String
    let bio: String

    enum CodingKeys: String, CodingKey {
        case id, username, bio
        case displayName = "display_name"
    }
}

struct MelodyFollow: Decodable {
    let followerID: UUID
    let followingID: UUID

    enum CodingKeys: String, CodingKey {
        case followerID = "follower_id"
        case followingID = "following_id"
    }
}

struct MelodyFollowInsert: Encodable {
    let followerID: UUID
    let followingID: UUID

    enum CodingKeys: String, CodingKey {
        case followerID = "follower_id"
        case followingID = "following_id"
    }
}

struct MelodyPost: Codable, Identifiable {
    let id: UUID
    let authorID: UUID
    let mediaPath: String
    let mediaType: String
    let caption: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, caption
        case authorID = "author_id"
        case mediaPath = "media_path"
        case mediaType = "media_type"
        case createdAt = "created_at"
    }
}

@MainActor
final class MelodyProfileStore: ObservableObject {
    @Published private(set) var profile: MelodyProfile?
    @Published private(set) var followersCount = 0
    @Published private(set) var followingCount = 0
    @Published private(set) var posts: [MelodyPost] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let client = SupabaseConfig.client
    private var loadedUserID: UUID?

    func load(userID: UUID, email: String) async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let rows: [MelodyProfile] = try await client
                .from("melody_profiles")
                .select()
                .eq("id", value: userID)
                .limit(1)
                .execute()
                .value

            if let existing = rows.first {
                profile = existing
            } else {
                let suggestedName = email.split(separator: "@").first.map(String.init) ?? "Member"
                let inserted: [MelodyProfile] = try await client
                    .from("melody_profiles")
                    .insert(MelodyProfileInsert(
                        id: userID,
                        username: nil,
                        displayName: suggestedName,
                        bio: ""
                    ))
                    .select()
                    .execute()
                    .value
                profile = inserted.first
            }

            let followers: [MelodyFollow] = try await client
                .from("melody_follows")
                .select("follower_id,following_id")
                .eq("following_id", value: userID)
                .execute()
                .value

            let following: [MelodyFollow] = try await client
                .from("melody_follows")
                .select("follower_id,following_id")
                .eq("follower_id", value: userID)
                .execute()
                .value

            let userPosts: [MelodyPost] = try await client
                .from("melody_posts")
                .select()
                .eq("author_id", value: userID)
                .order("created_at", ascending: false)
                .execute()
                .value

            followersCount = followers.count
            followingCount = following.count
            posts = userPosts
            loadedUserID = userID
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func profileDidUpdate(_ updated: MelodyProfile) {
        profile = updated
    }

    func updateProfile(userID: UUID, username: String, displayName: String, bio: String) async throws -> MelodyProfile {
        let cleanUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let payload = MelodyProfileUpdate(
            username: cleanUsername.isEmpty ? nil : cleanUsername.lowercased(),
            displayName: displayName.trimmingCharacters(in: .whitespacesAndNewlines),
            bio: bio.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        let updated: [MelodyProfile] = try await client
            .from("melody_profiles")
            .update(payload)
            .eq("id", value: userID)
            .select()
            .execute()
            .value

        guard let saved = updated.first else {
            throw NSError(domain: "MelodyProfile", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "Your profile could not be updated."
            ])
        }
        profile = saved
        return saved
    }
}
