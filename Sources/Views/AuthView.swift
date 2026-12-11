import SwiftUI
import UIKit

struct AuthView: View {
    @EnvironmentObject private var model: AppModel
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text("melody")
                .font(.system(size: 38, weight: .semibold, design: .rounded))
                .tracking(-1.8)
                .foregroundStyle(AppTheme.primary)

            Text("A place to keep up with your people.")
                .font(.system(size: 16))
                .foregroundStyle(AppTheme.secondary)
                .padding(.top, 8)

            VStack(spacing: 12) {
                inputField("Email", text: $email, contentType: .emailAddress)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()

                SecureField("Password", text: $password)
                    .textContentType(isCreatingAccount ? .newPassword : .password)
                    .padding(.horizontal, 16)
                    .frame(height: 54)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))
            }
            .padding(.top, 38)

            if let message = model.authMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.accent)
                    .padding(.top, 14)
            }

            if let error = model.authError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red.opacity(0.9))
                    .padding(.top, 14)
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
                        ProgressView().tint(.black)
                    } else {
                        Text(isCreatingAccount ? "Create account" : "Continue")
                            .fontWeight(.semibold)
                    }
                    Spacer()
                }
                .frame(height: 54)
                .foregroundStyle(.black)
                .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 14))
            }
            .disabled(model.isWorking || email.isEmpty || password.count < 6)
            .opacity(model.isWorking || email.isEmpty || password.count < 6 ? 0.55 : 1)
            .padding(.top, 18)

            Button {
                isCreatingAccount.toggle()
                model.authError = nil
                model.authMessage = nil
            } label: {
                HStack(spacing: 5) {
                    Text(isCreatingAccount ? "Already have an account?" : "New here?")
                        .foregroundStyle(AppTheme.secondary)
                    Text(isCreatingAccount ? "Sign in" : "Create an account")
                        .foregroundStyle(AppTheme.primary)
                }
                .font(.system(size: 14, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.top, 22)
            }

            Spacer()
            Text("By continuing, you agree to use Melody respectfully.")
                .font(.system(size: 11))
                .foregroundStyle(AppTheme.secondary.opacity(0.75))
                .frame(maxWidth: .infinity)
                .padding(.bottom, 18)
        }
        .padding(.horizontal, 26)
        .background(AppTheme.background.ignoresSafeArea())
    }

    private func inputField(
        _ title: String,
        text: Binding<String>,
        contentType: UITextContentType
    ) -> some View {
        TextField(title, text: text)
            .textContentType(contentType)
            .padding(.horizontal, 16)
            .frame(height: 54)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))
    }
}
