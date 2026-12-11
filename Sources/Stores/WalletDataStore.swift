import Foundation
import Observation
import Supabase

struct WellPayProfile: Decodable {
    let id: UUID
    let displayName: String?
    let preferredCurrency: String

    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "display_name"
        case preferredCurrency = "preferred_currency"
    }
}

struct WellPayWalletAccount: Decodable, Identifiable {
    let id: UUID
    let currency: String
    let status: String
}

struct WellPayPaymentMethod: Decodable, Identifiable {
    let id: UUID
    let provider: String
    let brand: String?
    let last4: String
    let expMonth: Int?
    let expYear: Int?
    let isDefault: Bool

    enum CodingKeys: String, CodingKey {
        case id, provider, brand, last4
        case expMonth = "exp_month"
        case expYear = "exp_year"
        case isDefault = "is_default"
    }
}

struct WellPayTransaction: Decodable, Identifiable {
    let id: UUID
    let amountMinor: Int64
    let currency: String
    let direction: String
    let status: String
    let category: String
    let merchantName: String?
    let description: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, currency, direction, status, category, description
        case amountMinor = "amount_minor"
        case merchantName = "merchant_name"
        case createdAt = "created_at"
    }

    var formattedAmount: String {
        let amount = Decimal(amountMinor) / 100
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "\(amount) \(currency)"
    }
}

private struct ProfileUpdate: Encodable {
    let displayName: String

    enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
    }
}

@MainActor
@Observable
final class WalletDataStore {
    private(set) var profile: WellPayProfile?
    private(set) var accounts: [WellPayWalletAccount] = []
    private(set) var paymentMethods: [WellPayPaymentMethod] = []
    private(set) var transactions: [WellPayTransaction] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    func load() async {
        guard let client = SupabaseService.client else {
            errorMessage = "Не найдена конфигурация Supabase."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let user = try await client.auth.session.user

            profile = try await client
                .from("profiles")
                .select("id, display_name, preferred_currency")
                .eq("id", value: user.id)
                .single()
                .execute()
                .value

            accounts = try await client
                .from("wallet_accounts")
                .select("id, currency, status")
                .order("created_at", ascending: true)
                .execute()
                .value

            paymentMethods = try await client
                .from("payment_methods")
                .select("id, provider, brand, last4, exp_month, exp_year, is_default")
                .order("created_at", ascending: false)
                .execute()
                .value

            transactions = try await client
                .from("wallet_transactions")
                .select("id, amount_minor, currency, direction, status, category, merchant_name, description, created_at")
                .order("created_at", ascending: false)
                .limit(10)
                .execute()
                .value
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }

    func removePaymentMethod(id: UUID) async {
        guard let client = SupabaseService.client else {
            errorMessage = "Не найдена конфигурация Supabase."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await client
                .from("payment_methods")
                .delete()
                .eq("id", value: id)
                .execute()
            paymentMethods.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateDisplayName(_ value: String) async {
        guard let client = SupabaseService.client else { return }
        let name = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 80 else {
            errorMessage = "Имя должно содержать от 1 до 80 символов."
            return
        }

        do {
            let user = try await client.auth.session.user
            try await client
                .from("profiles")
                .update(ProfileUpdate(displayName: name))
                .eq("id", value: user.id)
                .execute()
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
