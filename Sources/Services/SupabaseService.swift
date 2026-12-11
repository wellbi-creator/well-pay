import Foundation
import Supabase

enum SupabaseService {
    static let client: SupabaseClient? = {
        guard
            let urlString = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
            let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_PUBLISHABLE_KEY") as? String,
            let url = URL(string: urlString),
            !key.isEmpty,
            !key.contains("PASTE_YOUR")
        else {
            return nil
        }

        return SupabaseClient(supabaseURL: url, supabaseKey: key)
    }()
}
