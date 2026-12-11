import Foundation
import Supabase

enum SupabaseConfig {
    static let url = URL(string: "https://vezpcrvdswyvcwdzyxnr.supabase.co")!
    static let publishableKey = "sb_publishable_M--uSWMfn3aXRzCf_9DceA_M1ttIkz4"
    static let client = SupabaseClient(
        supabaseURL: url,
        supabaseKey: publishableKey
    )
}
