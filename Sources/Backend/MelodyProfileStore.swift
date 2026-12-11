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
        if let username { return "@\(username)" }
        let fallback = displayName.lowercased().filter { $0.isLetter || $0.isNumber || $0 == "_" }
        return "@\(fallback.isEmpty ? "member" : fallback)"
    }
}


struct CarbyneProfileMedia: Decodable {
    let id: UUID
    var avatarPath: String?
    var bannerPath: String?

    enum CodingKeys: String, CodingKey {
        case id
        case avatarPath = "avatar_path"
        case bannerPath = "banner_path"
    }
}

struct CarbyneProfileMediaWrite: Encodable {
    let id: UUID
    var avatarPath: String?
    var bannerPath: String?

    enum CodingKeys: String, CodingKey {
        case id
        case avatarPath = "avatar_path"
        case bannerPath = "banner_path"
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

struct MelodyAvatarPathUpdate: Encodable {
    let avatarPath: String
    enum CodingKeys: String, CodingKey { case avatarPath = "avatar_path" }
}

struct MelodyBannerPathUpdate: Encodable {
    let bannerPath: String
    enum CodingKeys: String, CodingKey { case bannerPath = "banner_path" }
}

enum MelodyProfileImageKind: Equatable {
    case avatar
    case banner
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
    @Published private(set) var avatarURL: URL?
    @Published private(set) var bannerURL: URL?
    @Published private(set) var postImageURLs: [UUID: URL] = [:]
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let client = SupabaseConfig.client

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

            async let carbyneMediaRequest: [CarbyneProfileMedia] = client
                .from("profiles")
                .select("id,avatar_path,banner_path")
                .eq("id", value: userID)
                .limit(1)
                .execute()
                .value

            async let followersRequest: [MelodyFollow] = client
                .from("melody_follows")
                .select("follower_id,following_id")
                .eq("following_id", value: userID)
                .execute()
                .value

            async let followingRequest: [MelodyFollow] = client
                .from("melody_follows")
                .select("follower_id,following_id")
                .eq("follower_id", value: userID)
                .execute()
                .value

            async let postsRequest: [MelodyPost] = client
                .from("melody_posts")
                .select()
                .eq("author_id", value: userID)
                .order("created_at", ascending: false)
                .execute()
                .value

            let (followers, following, userPosts, carbyneMediaRows) = try await (
                followersRequest,
                followingRequest,
                postsRequest,
                carbyneMediaRequest
            )

            followersCount = followers.count
            followingCount = following.count
            posts = userPosts
            guard var loadedProfile = profile else {
                throw NSError(domain: "MelodyProfile", code: 4, userInfo: [
                    NSLocalizedDescriptionKey: "Your profile record could not be loaded."
                ])
            }
            // Carbyne owns the canonical avatar and banner paths. Melody reads
            // those same paths instead of maintaining duplicate profile images.
            loadedProfile.avatarPath = carbyneMediaRows.first?.avatarPath
            loadedProfile.bannerPath = carbyneMediaRows.first?.bannerPath
            profile = loadedProfile
            await refreshMedia(for: loadedProfile)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func configure(profile: MelodyProfile) {
        self.profile = profile
    }

    func profileDidUpdate(_ updated: MelodyProfile) {
        profile = updated
        Task { await refreshMedia(for: updated) }
    }

    func refreshMedia(for profile: MelodyProfile) async {
        // Carbyne's avatars bucket is public by design and shared by both apps.
        avatarURL = profile.avatarPath.flatMap { try? client.storage.from("avatars").getPublicURL(path: $0) }
        bannerURL = profile.bannerPath.flatMap { try? client.storage.from("avatars").getPublicURL(path: $0) }

        let imagePosts = posts.filter { $0.mediaType == "image" }
        guard !imagePosts.isEmpty else {
            postImageURLs = [:]
            return
        }

        do {
            let results = try await client.storage
                .from("melody-media")
                .createSignedURLs(paths: imagePosts.map(\.mediaPath), expiresIn: 3600)

            var urlsByPath: [String: URL] = [:]
            for result in results {
                if case let .success(path, signedURL) = result {
                    urlsByPath[path] = signedURL
                }
            }
            postImageURLs = Dictionary(
                uniqueKeysWithValues: imagePosts.compactMap { post in
                    guard let url = urlsByPath[post.mediaPath] else { return nil }
                    return (post.id, url)
                }
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func uploadProfileImage(data: Data, userID: UUID, kind: MelodyProfileImageKind) async throws -> MelodyProfile {
        guard data.count <= 5 * 1024 * 1024 else {
            throw NSError(domain: "MelodyProfile", code: 413, userInfo: [
                NSLocalizedDescriptionKey: "Profile images must be 5 MB or smaller."
            ])
        }

        let folder = kind == .avatar ? "avatar" : "banner"
        let path = "\(userID.uuidString.lowercased())/profile/\(folder)-\(UUID().uuidString).jpg"
        _ = try await client.storage.from("avatars").upload(
            path,
            data,
            options: FileOptions(cacheControl: "86400", contentType: "image/jpeg", upsert: false)
        )

        let write: CarbyneProfileMediaWrite
        switch kind {
        case .avatar:
            write = CarbyneProfileMediaWrite(id: userID, avatarPath: path, bannerPath: nil)
        case .banner:
            write = CarbyneProfileMediaWrite(id: userID, avatarPath: nil, bannerPath: path)
        }
        try await client.from("profiles")
            .upsert(write, onConflict: "id")
            .execute()

        guard var updated = profile else {
            throw NSError(domain: "MelodyProfile", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "The image was uploaded, but your Melody profile is unavailable."
            ])
        }
        switch kind {
        case .avatar: updated.avatarPath = path
        case .banner: updated.bannerPath = path
        }
        profile = updated
        await refreshMedia(for: updated)
        return updated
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

        guard var saved = updated.first else {
            throw NSError(domain: "MelodyProfile", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "Your profile could not be updated."
            ])
        }
        // The identity form updates Melody-only fields; keep the shared Carbyne media paths.
        saved.avatarPath = profile?.avatarPath
        saved.bannerPath = profile?.bannerPath
        profile = saved
        return saved
    }
}
