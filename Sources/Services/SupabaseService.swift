import Foundation
import Supabase

enum SupabaseService {
    private static let config: [String: String] = {
        guard
            let url = Bundle.main.url(forResource: "WellPayConfig", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let values = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: String]
        else {
            return [:]
        }
        return values
    }()

    static let client: SupabaseClient? = {
        guard
            let urlString = config["SUPABASE_URL"],
            let key = config["SUPABASE_PUBLISHABLE_KEY"],
            let url = URL(string: urlString),
            !key.isEmpty,
            !key.contains("PASTE_YOUR")
        else {
            return nil
        }

        return SupabaseClient(supabaseURL: url, supabaseKey: key)
    }()
}
