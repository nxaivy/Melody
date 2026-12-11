import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    var body: some View {
        Group {
            if model.session != nil {
                signedInView
            } else {
                authenticationView
            }
        }
        .preferredColorScheme(.dark)
    }

    private var authenticationView: some View {
        VStack(alignment: .leading, spacing: 28) {
            Spacer()

            VStack(alignment: .leading, spacing: 8) {
                Text("Melody")
                    .font(.system(size: 38, weight: .semibold, design: .rounded))
                Text(isCreatingAccount ? "Create your account." : "A place to connect.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 14) {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))

                SecureField("Password", text: $password)
                    .textContentType(isCreatingAccount ? .newPassword : .password)
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
            }

            if let message = model.authMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if let error = model.authError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Button {
                Task {
                    if isCreatingAccount {
                        await model.signUp(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
                    } else {
                        await model.signIn(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
                    }
                }
            } label: {
                HStack {
                    Spacer()
                    if model.isWorking {
                        ProgressView()
                    } else {
                        Text(isCreatingAccount ? "Create account" : "Sign in")
                            .fontWeight(.semibold)
                    }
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
            .font(.footnote)
            .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .background(Color(uiColor: .systemBackground))
    }

    private var signedInView: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("Melody")
                .font(.system(size: 34, weight: .semibold, design: .rounded))
            Text(model.currentEmail)
                .foregroundStyle(.secondary)
            Text("Your account is connected.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button("Sign out", role: .destructive) {
                Task { await model.signOut() }
            }
            .padding(.top, 12)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color(uiColor: .systemBackground))
    }
}
