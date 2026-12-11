import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Group {
            if model.session != nil {
                ProfileView()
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
        VStack(alignment: .leading, spacing: 28) {
            Spacer()
            VStack(alignment: .leading, spacing: 8) {
                Text("Melody").font(.system(size: 38, weight: .semibold, design: .rounded))
                Text(isCreatingAccount ? "Create your account." : "A place to connect.")
                    .font(.title3).foregroundStyle(.secondary)
            }
            VStack(spacing: 14) {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress).keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                SecureField("Password", text: $password)
                    .textContentType(isCreatingAccount ? .newPassword : .password)
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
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
                .padding(16)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
                .foregroundStyle(.black)
            }
            .disabled(model.isWorking || email.isEmpty || password.isEmpty)
            Button(isCreatingAccount ? "Already have an account? Sign in" : "New here? Create an account") {
                isCreatingAccount.toggle()
                model.authError = nil
                model.authMessage = nil
            }
            .font(.footnote).foregroundStyle(.secondary)
            Spacer()
        }
        .padding(24).frame(maxWidth: 480).frame(maxWidth: .infinity)
        .background(Color(uiColor: .systemBackground))
    }
}

private struct ProfileView: View {
    @EnvironmentObject private var model: AppModel
    @State private var selectedProfileTab = 0
    @State private var selectedNavigation = 3
    @State private var showingEditAlert = false
    @State private var showingOptions = false

    private var handle: String {
        let name = model.currentEmail.split(separator: "@").first.map(String.init) ?? "member"
        return "@" + name.replacingOccurrences(of: ".", with: "_")
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if selectedNavigation == 3 {
                profileContent
            } else {
                destinationPlaceholder
            }
        }
        .background(Color(uiColor: .systemBackground))
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomBar
        }
        .alert("Edit profile", isPresented: $showingEditAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Profile editing will be connected to your Melody profile settings next.")
        }
        .confirmationDialog("Profile options", isPresented: $showingOptions, titleVisibility: .visible) {
            Button("Share profile") { }
            Button("Sign out", role: .destructive) {
                Task { await model.signOut() }
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    private var topBar: some View {
        HStack {
            Button { } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .frame(width: 40, height: 44)
            }
            .foregroundStyle(.primary)
            Spacer()
            Text(selectedNavigation == 3 ? handle : navigationTitle)
                .font(.system(size: 17, weight: .semibold))
                .lineLimit(1)
            Spacer()
            Button { selectedNavigation = 1 } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 21, weight: .regular))
                    .frame(width: 40, height: 44)
            }
            .foregroundStyle(.primary)
            Button { showingOptions = true } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 21, weight: .medium))
                    .frame(width: 34, height: 44)
            }
            .foregroundStyle(.primary)
        }
        .padding(.horizontal, 12)
        .frame(height: 48)
    }

    private var navigationTitle: String {
        ["Home", "Search", "Messages", handle][selectedNavigation]
    }

    private var profileContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                coverAndAvatar
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 6) {
                            Text("Your name")
                                .font(.system(size: 23, weight: .bold))
                            if false {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(.blue)
                            }
                        }
                        Text(handle)
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)
                    }

                    statsRow.padding(.top, 20)

                    HStack(spacing: 10) {
                        Button { showingEditAlert = true } label: {
                            Text("Edit profile")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 9))
                        }
                        .foregroundStyle(.primary)
                        ShareLink(item: "Find me on Melody: \(handle)") {
                            Text("Share profile")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 9))
                        }
                        .foregroundStyle(.primary)
                        Button { showingOptions = true } label: {
                            Image(systemName: "person.badge.plus")
                                .font(.system(size: 17, weight: .medium))
                                .frame(width: 44, height: 42)
                                .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 9))
                        }
                        .foregroundStyle(.primary)
                    }
                    .padding(.top, 16)

                    Text("Add a bio to tell people a little about yourself.")
                        .font(.system(size: 14))
                        .lineSpacing(3)
                        .padding(.top, 17)

                    profileTabs.padding(.top, 20)
                }
                .padding(.horizontal, 20)

                if selectedProfileTab == 0 {
                    emptyPosts
                } else {
                    emptyTab
                }
            }
        }
    }

    private var coverAndAvatar: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.20, green: 0.24, blue: 0.29), Color(red: 0.10, green: 0.12, blue: 0.16)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 58, weight: .ultraLight))
                    .foregroundStyle(.white.opacity(0.18))
                    .offset(y: 12)
            }
            .frame(height: 166)
            .clipped()

            ZStack {
                Circle().fill(Color(uiColor: .tertiarySystemBackground))
                Image(systemName: "person.fill")
                    .font(.system(size: 43, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 104, height: 104)
            .overlay(Circle().stroke(Color(uiColor: .systemBackground), lineWidth: 4))
            .offset(y: 52)
        }
        .padding(.bottom, 52)
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            stat(value: "0", label: "Following")
            stat(value: "0", label: "Followers")
            stat(value: "0", label: "Likes")
        }
    }

    private func stat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.system(size: 19, weight: .bold))
            Text(label).font(.system(size: 14)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var profileTabs: some View {
        HStack(spacing: 0) {
            profileTab(icon: "square.grid.3x3", index: 0)
            profileTab(icon: "heart", index: 1)
            profileTab(icon: "bookmark", index: 2)
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color(uiColor: .separator)).frame(height: 0.5).offset(y: 8)
        }
    }

    private func profileTab(icon: String, index: Int) -> some View {
        Button { selectedProfileTab = index } label: {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: selectedProfileTab == index ? .semibold : .regular))
                    .foregroundStyle(selectedProfileTab == index ? Color.primary : Color.secondary)
                Rectangle()
                    .fill(selectedProfileTab == index ? Color.primary : Color.clear)
                    .frame(height: 2)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var emptyPosts: some View {
        VStack(spacing: 10) {
            Image(systemName: "square.grid.3x3")
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(.secondary)
            Text("No posts yet")
                .font(.system(size: 17, weight: .semibold))
            Text("Your posts will show up here.")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 58)
    }

    private var emptyTab: some View {
        Text(selectedProfileTab == 1 ? "Posts you like will appear here." : "Posts you save will appear here.")
            .font(.system(size: 14))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 58)
    }

    private var destinationPlaceholder: some View {
        VStack(spacing: 10) {
            Image(systemName: ["house", "magnifyingglass", "bubble.left.and.bubble.right", "person"][selectedNavigation])
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(.secondary)
            Text(navigationTitle).font(.system(size: 19, weight: .semibold))
            Text("This section is coming next.")
                .font(.system(size: 14)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var bottomBar: some View {
        HStack {
            navigationButton("house", index: 0)
            Spacer()
            navigationButton("magnifyingglass", index: 1)
            Spacer()
            navigationButton("bubble.left.and.bubble.right", index: 2)
            Spacer()
            navigationButton("person", index: 3)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
        .frame(maxWidth: 360)
        .modifier(AdaptiveNavigationGlass())
        .padding(.horizontal, 24)
        .padding(.bottom, 5)
        .frame(maxWidth: .infinity)
    }

    private func navigationButton(_ icon: String, index: Int) -> some View {
        Button { selectedNavigation = index } label: {
            Image(systemName: selectedNavigation == index && index == 3 ? "person.fill" : icon)
                .font(.system(size: 23, weight: .regular))
                .foregroundStyle(selectedNavigation == index ? Color.primary : Color.secondary)
                .frame(width: 42, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}


private struct AdaptiveNavigationGlass: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: Capsule())
        } else {
            content.background(.ultraThinMaterial, in: Capsule())
        }
    }
}
