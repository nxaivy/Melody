import SwiftUI
import PhotosUI
import UIKit

struct RootView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Group {
            if model.session != nil {
                MelodyProfileScreen()
            } else {
                AuthenticationView()
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct AuthenticationView: View {
    @EnvironmentObject private var model: AppModel
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            Spacer()
            VStack(alignment: .leading, spacing: 8) {
                Text("Melody")
                    .font(.system(size: 38, weight: .semibold, design: .rounded))
                Text(isCreatingAccount ? "Create your account." : "A place to connect.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(15)
                    .background(.secondary.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))

                SecureField("Password", text: $password)
                    .textContentType(isCreatingAccount ? .newPassword : .password)
                    .padding(15)
                    .background(.secondary.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))
            }

            if let message = model.authMessage {
                Text(message).font(.footnote).foregroundStyle(.secondary)
            }
            if let error = model.authError {
                Text(error).font(.footnote).foregroundStyle(.red)
            }

            Button {
                Task {
                    let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
                    if isCreatingAccount {
                        await model.signUp(email: cleanEmail, password: password)
                    } else {
                        await model.signIn(email: cleanEmail, password: password)
                    }
                }
            } label: {
                HStack {
                    Spacer()
                    if model.isWorking { ProgressView() }
                    else { Text(isCreatingAccount ? "Create account" : "Sign in").fontWeight(.semibold) }
                    Spacer()
                }
                .padding(15)
                .background(.white, in: RoundedRectangle(cornerRadius: 13))
                .foregroundStyle(.black)
            }
            .disabled(model.isWorking || email.isEmpty || password.isEmpty)

            Button(isCreatingAccount ? "Already have an account? Sign in" : "New here? Create an account") {
                isCreatingAccount.toggle()
                model.authError = nil
                model.authMessage = nil
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .background(Color(uiColor: .systemBackground))
    }
}

private struct MelodyProfileScreen: View {
    @EnvironmentObject private var auth: AppModel
    @StateObject private var store = MelodyProfileStore()
    @State private var showingEditor = false
    @State private var showingSignOut = false

    private var userID: UUID? { auth.session?.user.id }

    private var displayHandle: String {
        store.profile?.handle ?? "@member"
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading && store.profile == nil {
                    ProgressView("Loading profile")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = store.errorMessage, store.profile == nil {
                    VStack(spacing: 12) {
                        Image(systemName: "person.crop.circle.badge.exclamationmark")
                            .font(.system(size: 34, weight: .light))
                            .foregroundStyle(.secondary)
                        Text("Couldn't load your profile")
                            .font(.system(size: 18, weight: .semibold))
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Try again") { Task { await loadProfile() } }
                    }
                    .padding(28)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let profile = store.profile {
                    profileContent(profile)
                }
            }
            .background(Color(uiColor: .systemBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(displayHandle)
                        .font(.system(size: 17, weight: .semibold))
                        .lineLimit(1)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Sign out", role: .destructive) {
                            Task { await auth.signOut() }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 19, weight: .semibold))
                            .frame(width: 34, height: 34)
                            .contentShape(Rectangle())
                    }
                }
            }
            .navigationDestination(isPresented: $showingEditor) {
                if let profile = store.profile, let userID {
                    MelodyProfileEditor(profile: profile, userID: userID) { updated in
                        store.profileDidUpdate(updated)
                    }
                }
            }
            .task { await loadProfile() }
        }
    }

    private func loadProfile() async {
        guard let userID else { return }
        await store.load(userID: userID, email: auth.currentEmail)
    }

    @ViewBuilder
    private func profileContent(_ profile: MelodyProfile) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                ZStack(alignment: .bottom) {
                    Group {
                        if let bannerURL = store.bannerURL {
                            AsyncImage(url: bannerURL) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                bannerPlaceholder
                            }
                        } else {
                            bannerPlaceholder
                        }
                    }
                    .frame(height: 158)
                    .clipped()

                    Text("MELODY")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .tracking(4)
                        .foregroundStyle(.white.opacity(0.22))
                        .padding(.bottom, 20)

                    profileAvatar(profile)
                        .offset(y: 48)
                }
                .padding(.bottom, 49)

                VStack(alignment: .leading, spacing: 0) {
                    Text(profile.displayName.isEmpty ? "Your name" : profile.displayName)
                        .font(.system(size: 23, weight: .bold))

                    Text(profile.handle)
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .padding(.top, 3)

                    HStack(spacing: 0) {
                        statistic(store.followingCount, "Following")
                        statistic(store.followersCount, "Followers")
                        statistic(store.posts.count, "Posts")
                    }
                    .padding(.top, 20)

                    HStack(spacing: 10) {
                        Button {
                            showingEditor = true
                        } label: {
                            Text("Edit profile")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(.secondary.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)

                        ShareLink(item: "Find me on Melody: \(profile.handle)") {
                            Text("Share profile")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(.secondary.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 16)

                    Text(profile.bio.isEmpty ? "Add a bio to tell people a little about yourself." : profile.bio)
                        .font(.system(size: 14))
                        .foregroundStyle(profile.bio.isEmpty ? .secondary : .primary)
                        .lineSpacing(3)
                        .padding(.top, 17)

                    Divider().padding(.top, 22)

                    HStack {
                        Image(systemName: "square.grid.3x3")
                            .font(.system(size: 19, weight: .medium))
                        Spacer()
                        Text("Posts")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Image(systemName: "bookmark")
                            .font(.system(size: 19))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 13)

                    if store.posts.isEmpty {
                        VStack(spacing: 9) {
                            Image(systemName: "camera")
                                .font(.system(size: 28, weight: .light))
                                .foregroundStyle(.secondary)
                            Text("Nothing here yet")
                                .font(.system(size: 17, weight: .semibold))
                            Text("Your posts will appear here when you share something.")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 50)
                    } else {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 3), spacing: 2) {
                            ForEach(store.posts) { post in
                                ZStack(alignment: .bottomLeading) {
                                    Group {
                                        if let imageURL = store.postImageURLs[post.id] {
                                            AsyncImage(url: imageURL) { image in
                                                image.resizable().scaledToFill()
                                            } placeholder: {
                                                Rectangle().fill(.secondary.opacity(0.18))
                                            }
                                        } else {
                                            Rectangle().fill(.secondary.opacity(0.18))
                                        }
                                    }
                                    .aspectRatio(1, contentMode: .fit)
                                    .clipped()
                                    if post.mediaType == "video" {
                                        Image(systemName: "play.fill")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .padding(7)
                                            .background(.black.opacity(0.55), in: Circle())
                                            .padding(7)
                                    }
                                    if !post.caption.isEmpty {
                                        Text(post.caption)
                                            .font(.system(size: 10, weight: .medium))
                                            .lineLimit(2)
                                            .padding(5)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(.black.opacity(0.55))
                                    }
                                }
                            }
                        }
                    }

                    if let error = store.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .padding(.top, 12)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .refreshable { await loadProfile() }
    }

    private func profileAvatar(_ profile: MelodyProfile) -> some View {
        Group {
            if let avatarURL = store.avatarURL {
                AsyncImage(url: avatarURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    avatarInitial(profile)
                }
            } else {
                avatarInitial(profile)
            }
        }
        .frame(width: 104, height: 104)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color(uiColor: .systemBackground), lineWidth: 4))
    }

    private var bannerPlaceholder: some View {
        Rectangle()
            .fill(LinearGradient(
                colors: [Color(red: 0.19, green: 0.22, blue: 0.27), Color(red: 0.10, green: 0.12, blue: 0.15)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
    }

    private func avatarInitial(_ profile: MelodyProfile) -> some View {
        ZStack {
            Circle().fill(Color(uiColor: .secondarySystemBackground))
            Text(String((profile.displayName.isEmpty ? "M" : profile.displayName).prefix(1)).uppercased())
                .font(.system(size: 38, weight: .medium, design: .rounded))
                .foregroundStyle(.primary)
        }
    }

    private func statistic(_ value: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value.formatted())
                .font(.system(size: 19, weight: .bold))
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct MelodyProfileEditor: View {
    @Environment(\.dismiss) private var dismiss
    let profile: MelodyProfile
    let userID: UUID
    let onSave: (MelodyProfile) -> Void

    @State private var username: String
    @State private var displayName: String
    @State private var bio: String
    @StateObject private var mediaStore = MelodyProfileStore()
    @State private var avatarSelection: PhotosPickerItem?
    @State private var bannerSelection: PhotosPickerItem?
    @State private var isSaving = false
    @State private var isUploading = false
    @State private var errorMessage: String?

    init(profile: MelodyProfile, userID: UUID, onSave: @escaping (MelodyProfile) -> Void) {
        self.profile = profile
        self.userID = userID
        self.onSave = onSave
        _username = State(initialValue: profile.username ?? "")
        _displayName = State(initialValue: profile.displayName)
        _bio = State(initialValue: profile.bio)
    }

    var body: some View {
        Form {
            Section("Photos") {
                PhotosPicker(selection: $avatarSelection, matching: .images) {
                    Label("Change profile photo", systemImage: "person.crop.circle")
                }
                PhotosPicker(selection: $bannerSelection, matching: .images) {
                    Label("Change cover photo", systemImage: "photo")
                }
                if isUploading {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Uploading photo…").foregroundStyle(.secondary)
                    }
                }
            }

            Section("Identity") {
                TextField("Display name", text: $displayName)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)
                HStack(spacing: 4) {
                    Text("@").foregroundStyle(.secondary)
                    TextField("username", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }

            Section {
                TextField("Write a short bio", text: $bio, axis: .vertical)
                    .lineLimit(3...5)
                HStack {
                    Spacer()
                    Text("\(bio.count)/160")
                        .font(.caption)
                        .foregroundStyle(bio.count > 160 ? .red : .secondary)
                }
            } header: {
                Text("About")
            }

            if let errorMessage {
                Section {
                    Text(errorMessage).foregroundStyle(.red)
                }
            }

            Section {
                Button {
                    save()
                } label: {
                    HStack {
                        Spacer()
                        if isSaving { ProgressView() }
                        else { Text("Save changes").fontWeight(.semibold) }
                        Spacer()
                    }
                }
                .disabled(isSaving || isUploading || displayName.trimmingCharacters(in: .whitespaces).isEmpty || bio.count > 160 || username.count > 24 || (!username.isEmpty && username.count < 3))
            }
        }
        .navigationTitle("Edit profile")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: avatarSelection) { newItem in
            upload(newItem, kind: .avatar)
        }
        .onChange(of: bannerSelection) { newItem in
            upload(newItem, kind: .banner)
        }
        .onChange(of: username) { newValue in
            username = String(newValue.filter { $0.isLetter || $0.isNumber || $0 == "_" }.prefix(24))
        }
    }

    private func upload(_ item: PhotosPickerItem?, kind: MelodyProfileImageKind) {
        guard let item else { return }
        isUploading = true
        errorMessage = nil
        Task {
            do {
                guard let rawData = try await item.loadTransferable(type: Data.self),
                      let image = UIImage(data: rawData),
                      let jpeg = image.jpegData(compressionQuality: 0.82) else {
                    throw NSError(domain: "MelodyProfile", code: 3, userInfo: [
                        NSLocalizedDescriptionKey: "That image couldn't be processed."
                    ])
                }
                let saved = try await mediaStore.uploadProfileImage(data: jpeg, userID: userID, kind: kind)
                onSave(saved)
            } catch {
                errorMessage = error.localizedDescription
            }
            isUploading = false
        }
    }

    private func save() {
        isSaving = true
        errorMessage = nil
        Task {
            do {
                let saved = try await mediaStore.updateProfile(
                    userID: userID,
                    username: username,
                    displayName: displayName,
                    bio: bio
                )
                onSave(saved)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSaving = false
        }
    }
}
