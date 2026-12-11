import Foundation
import Observation
import Supabase

@MainActor
@Observable
final class AuthStore {
    private(set) var isSignedIn = false
    private(set) var isLoading = false
    private(set) var message: String?
    private(set) var pendingPhone: String?

    func restoreSession() async {
        guard let client = SupabaseService.client else {
            message = "Не удалось инициализировать подключение к Supabase. Проверьте конфигурацию приложения."
            return
        }

        do {
            _ = try await client.auth.session
            isSignedIn = true
        } catch {
            isSignedIn = false
        }
    }

    func sendCode(to phone: String) async {
        let digits = phone.filter(\.isNumber)
        guard phone.hasPrefix("+7"), digits.count == 11, digits.dropFirst().first == "9" else {
            message = "Введите российский мобильный номер в формате +7 9XX XXX-XX-XX."
            return
        }

        guard let client = SupabaseService.client else {
            message = "Не удалось инициализировать Supabase. Проверьте конфигурацию приложения."
            return
        }

        isLoading = true
        message = nil
        defer { isLoading = false }

        do {
            try await client.auth.signInWithOTP(phone: phone)
            pendingPhone = phone
            message = "Код отправлен. Проверьте SMS."
        } catch {
            message = error.localizedDescription
        }
    }

    func verifyCode(_ code: String) async {
        guard let client = SupabaseService.client, let phone = pendingPhone else { return }

        isLoading = true
        message = nil
        defer { isLoading = false }

        do {
            try await client.auth.verifyOTP(phone: phone, token: code, type: .sms)
            isSignedIn = true
            pendingPhone = nil
        } catch {
            message = error.localizedDescription
        }
    }

    func clearPendingPhone() {
        pendingPhone = nil
        message = nil
    }

    func signOut() async {
        guard let client = SupabaseService.client else { return }
        do {
            try await client.auth.signOut()
        } catch {
            message = error.localizedDescription
        }
        isSignedIn = false
    }
}
