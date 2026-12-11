import Foundation
import Combine
import Supabase

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var session: Session?
    @Published var authError: String?
    @Published var authMessage: String?
    @Published var isWorking = false

    private let client = SupabaseConfig.client

    var currentEmail: String {
        session?.user.email ?? ""
    }

    func restoreSession() async {
        do {
            session = try await client.auth.session
        } catch {
            session = nil
        }
    }

    func signIn(email: String, password: String) async {
        await authenticate {
            let signedInSession = try await client.auth.signIn(email: email, password: password)
            session = signedInSession
        }
    }

    func signUp(email: String, password: String) async {
        await authenticate {
            let response = try await client.auth.signUp(email: email, password: password)
            session = response.session
            authMessage = response.session == nil
                ? "Check your email to finish creating your account."
                : "Your account is ready."
        }
    }

    func signOut() async {
        do {
            try await client.auth.signOut()
            session = nil
        } catch {
            authError = error.localizedDescription
        }
    }

    private func authenticate(_ operation: () async throws -> Void) async {
        isWorking = true
        authError = nil
        authMessage = nil
        defer { isWorking = false }

        do {
            try await operation()
        } catch {
            authError = error.localizedDescription
        }
    }
}
