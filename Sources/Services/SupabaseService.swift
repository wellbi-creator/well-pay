import Foundation
import Supabase

enum SupabaseService {
    // Publishable keys are designed for use in client applications.
    // Access to user data is still protected by Supabase Auth and RLS.
    private static let supabaseURL = "https://zuabaqvfudstieemrjoe.supabase.co"
    private static let publishableKey = "sb_publishable_9-rgeKMZZzV47djDPjDJBA_NsIv5pO7"

    static let client: SupabaseClient? = {
        guard
            let url = URL(string: supabaseURL),
            !publishableKey.isEmpty
        else {
            return nil
        }

        return SupabaseClient(supabaseURL: url, supabaseKey: publishableKey)
    }()
}
