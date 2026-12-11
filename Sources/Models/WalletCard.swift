import Foundation

struct WalletCard: Identifiable, Hashable {
    let id: UUID
    let title: String
    let network: String
    let lastFour: String
    let balance: String
    let tintName: String

    static let preview = WalletCard(
        id: UUID(),
        title: "Моя карта",
        network: "МИР",
        lastFour: "••••  4821",
        balance: "— ₽",
        tintName: "graphite"
    )
}
