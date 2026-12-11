import SwiftUI

struct WalletHomeView: View {
    @Environment(AuthStore.self) private var auth
    @State private var data = WalletDataStore()
    @State private var selectedTab = 0
    @State private var displayNameDraft = ""
    @State private var cardToRemove: WellPayPaymentMethod?
    @State private var selectedTransaction: WellPayTransaction?
    @State private var selectedHistoryFilter = "Все"

    var body: some View {
        ZStack {
            WellPayTheme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case 1: cardsScreen
                    case 2: historyScreen
                    case 3: profileScreen
                    default: homeScreen
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                tabBar
            }
        }
        .task {
            await data.load()
            displayNameDraft = data.profile?.displayName ?? ""
        }
        .sheet(item: $selectedTransaction) { transaction in
            TransactionDetailView(transaction: transaction)
        }
        .confirmationDialog("Удалить карту?", isPresented: Binding(
            get: { cardToRemove != nil },
            set: { if !$0 { cardToRemove = nil } }
        ), titleVisibility: .visible) {
            Button("Удалить карту", role: .destructive) {
                guard let card = cardToRemove else { return }
                Task { await data.removePaymentMethod(id: card.id) }
                cardToRemove = nil
            }
            Button("Отмена", role: .cancel) { cardToRemove = nil }
        } message: {
            Text("Карта будет удалена из Well Pay. Это не закрывает банковский счёт.")
        }
        .alert("Не удалось обновить данные", isPresented: Binding(
            get: { data.errorMessage != nil },
            set: { if !$0 { data.clearError() } }
        )) {
            Button("Понятно", role: .cancel) { data.clearError() }
        } message: {
            Text(data.errorMessage ?? "")
        }
    }

    private var homeScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 25) {
                header
                walletSummary
                quickActions
                transactionSection(limit: 3)
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
        .refreshable { await data.load() }
    }

    private var header: some View {
        HStack {
            HStack(spacing: 11) {
                WellPayBrandMark(size: 39)
                VStack(alignment: .leading, spacing: 4) {
                    Text("WELL PAY")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .tracking(2.5)
                        .foregroundStyle(LinearGradient(colors: [WellPayTheme.accentLight, .white], startPoint: .leading, endPoint: .trailing))
                    Text(greeting)
                        .font(.system(size: 23, weight: .semibold))
                }
            }
            Spacer()
            Button { selectedTab = 3 } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 22))
                    .frame(width: 48, height: 48)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(WellPayTheme.stroke))
            }
        }
    }

    private var greeting: String {
        let name = data.profile?.displayName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? "Твой кошелёк" : "Привет, \(name)"
    }

    private var walletSummary: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("ОСНОВНОЙ КОШЕЛЁК")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.7)
                        .foregroundStyle(.white.opacity(0.58))
                    Text(data.accounts.first?.currency ?? "RUB")
                        .font(.system(size: 31, weight: .semibold, design: .rounded))
                }
                Spacer()
                Image(systemName: "wallet.bifold")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(.white.opacity(0.8))
            }
            HStack(spacing: 8) {
                Circle()
                    .fill(data.accounts.first?.status == "active" ? Color.green : Color.orange)
                    .frame(width: 7, height: 7)
                Text(walletStatus)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.72))
                Spacer()
                Text("Баланс появится после подключения банка")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.48))
            }
        }
        .padding(23)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 27)
                .fill(LinearGradient(
                    colors: [Color(red: 0.22, green: 0.17, blue: 0.38), Color(red: 0.075, green: 0.085, blue: 0.14)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .overlay(alignment: .topTrailing) {
                    Circle().fill(WellPayTheme.accentGlow).frame(width: 190).blur(radius: 28).offset(x: 45, y: -70)
                }
        }
        .overlay(RoundedRectangle(cornerRadius: 27).stroke(LinearGradient(colors: [WellPayTheme.accentLight.opacity(0.42), .white.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)))
        .shadow(color: .black.opacity(0.3), radius: 22, y: 12)
    }

    private var walletStatus: String {
        guard let status = data.accounts.first?.status else {
            return data.isLoading ? "Загрузка кошелька" : "Кошелёк не найден"
        }
        switch status {
        case "active": return "Кошелёк активен"
        case "pending": return "Ожидает подключения банка"
        case "suspended": return "Кошелёк приостановлен"
        case "closed": return "Кошелёк закрыт"
        default: return "Статус: \(status)"
        }
    }

    private var quickActions: some View {
        HStack(spacing: 12) {
            actionButton("creditcard", title: "Мои карты") { selectedTab = 1 }
            actionButton("clock.arrow.circlepath", title: "История") { selectedTab = 2 }
            actionButton("person.crop.circle", title: "Профиль") { selectedTab = 3 }
        }
    }

    private func actionButton(_ icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon).font(.system(size: 20)).foregroundStyle(WellPayTheme.accentLight)
                Text(title).font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(.white.opacity(0.88))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(WellPayTheme.stroke))
        }
    }

    private var cardsScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                screenTitle("Мои карты", subtitle: "Подключённые способы оплаты")
                if data.paymentMethods.isEmpty {
                    emptyState(
                        icon: "creditcard",
                        title: "Пока нет привязанных карт",
                        subtitle: "Когда появится банковский партнёр, карты можно будет подключать через его защищённую форму."
                    )
                } else {
                    ForEach(data.paymentMethods) { method in
                        paymentMethodRow(method)
                    }
                }
                Text("Well Pay хранит только токен платёжного провайдера и последние 4 цифры. Полный номер карты и CVV в приложении не сохраняются.")
                    .font(.footnote)
                    .foregroundStyle(WellPayTheme.muted)
                    .padding(.top, 4)
            }
            .padding(22)
        }
        .refreshable { await data.load() }
    }

    private func paymentMethodRow(_ method: WellPayPaymentMethod) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "creditcard.fill")
                .font(.title3)
                .frame(width: 48, height: 48)
                .background(WellPayTheme.accent.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(WellPayTheme.accent.opacity(0.2)))
            VStack(alignment: .leading, spacing: 5) {
                Text(method.brand?.uppercased() ?? method.provider.uppercased())
                    .font(.headline)
                Text("•••• \\(method.last4)")
                    .font(.subheadline)
                    .foregroundStyle(WellPayTheme.muted)
                if let month = method.expMonth, let year = method.expYear {
                    Text(String(format: "Действует до %02d/%02d", month, year % 100))
                        .font(.caption2)
                        .foregroundStyle(WellPayTheme.muted)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 8) {
                if method.isDefault {
                    Text("ОСНОВНАЯ")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(.white.opacity(0.7))
                }
                Menu {
                    Button(role: .destructive) {
                        cardToRemove = method
                    } label: {
                        Label("Удалить карту", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(WellPayTheme.muted)
                        .frame(width: 34, height: 34)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Действия с картой")
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(WellPayTheme.stroke))
    }

    private var historyScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                screenTitle("История", subtitle: "Операции по кошельку")
                Picker("Тип операции", selection: $selectedHistoryFilter) {
                    Text("Все").tag("Все")
                    Text("Входящие").tag("Входящие")
                    Text("Исходящие").tag("Исходящие")
                }
                .pickerStyle(.segmented)

                if filteredHistoryTransactions.isEmpty {
                    emptyState(
                        icon: "clock",
                        title: "Операций пока нет",
                        subtitle: selectedHistoryFilter == "Все"
                            ? "История пополнений и платежей появится после подключения платёжного партнёра."
                            : "Для этого фильтра операций пока нет."
                    )
                } else {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Операции")
                            .font(.title3.weight(.semibold))
                        ForEach(filteredHistoryTransactions) { transaction in
                            transactionRow(transaction)
                        }
                    }
                }
            }
            .padding(22)
        }
        .refreshable { await data.load() }
    }

    private var filteredHistoryTransactions: [WellPayTransaction] {
        switch selectedHistoryFilter {
        case "Входящие":
            return data.transactions.filter { $0.direction == "incoming" }
        case "Исходящие":
            return data.transactions.filter { $0.direction == "outgoing" }
        default:
            return data.transactions
        }
    }

    private func transactionSection(limit: Int) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Последние операции").font(.title3.weight(.semibold))
                Spacer()
                if limit == 3 {
                    Button("Все") { selectedTab = 2 }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(WellPayTheme.muted)
                }
            }
            if data.transactions.isEmpty {
                emptyState(
                    icon: "clock",
                    title: "Пока нет операций",
                    subtitle: "История пополнений и платежей появится после подключения платёжного партнёра."
                )
            } else {
                ForEach(Array(data.transactions.prefix(limit))) { transaction in
                    transactionRow(transaction)
                }
            }
        }
    }

    private func transactionRow(_ transaction: WellPayTransaction) -> some View {
        Button {
            selectedTransaction = transaction
        } label: {
            HStack(spacing: 13) {
                Image(systemName: transaction.direction == "incoming" ? "arrow.down.left" : "arrow.up.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(WellPayTheme.accentLight)
                    .frame(width: 42, height: 42)
                    .background(WellPayTheme.accent.opacity(0.14), in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(transaction.merchantName ?? transaction.description ?? categoryTitle(transaction.category))
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    Text(transaction.createdAt, format: .dateTime.day().month(.abbreviated).hour().minute())
                        .font(.caption)
                        .foregroundStyle(WellPayTheme.muted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(transaction.direction == "incoming" ? "+" : "−")\(transaction.formattedAmount)")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                    Text(transaction.status == "posted" ? "Выполнено" : transaction.status == "pending" ? "В обработке" : transaction.status == "failed" ? "Отклонено" : transaction.status)
                        .font(.caption2)
                        .foregroundStyle(WellPayTheme.muted)
                }
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(WellPayTheme.muted.opacity(0.7))
            }
            .contentShape(Rectangle())
            .padding(.vertical, 7)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
    }

    private func categoryTitle(_ category: String) -> String {
        switch category {
        case "payment": return "Оплата"
        case "transfer": return "Перевод"
        case "top_up": return "Пополнение"
        case "refund": return "Возврат"
        default: return category.capitalized
        }
    }

    private var profileScreen: some View {
        VStack(alignment: .leading, spacing: 22) {
            screenTitle("Профиль", subtitle: "Настройки аккаунта")
            HStack(spacing: 14) {
                Image(systemName: "person.fill")
                    .font(.title2)
                    .frame(width: 52, height: 52)
                    .background(.white.opacity(0.08), in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(data.profile?.displayName?.isEmpty == false ? data.profile!.displayName! : "Аккаунт Well Pay")
                        .font(.headline)
                    Text("Вход выполнен по номеру телефона")
                        .font(.caption)
                        .foregroundStyle(WellPayTheme.muted)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))

            VStack(alignment: .leading, spacing: 10) {
                Text("Отображаемое имя")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(WellPayTheme.muted)
                TextField("Как к тебе обращаться", text: $displayNameDraft)
                    .textInputAutocapitalization(.words)
                    .padding(15)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                Button {
                    Task { await data.updateDisplayName(displayNameDraft) }
                } label: {
                    Text("Сохранить имя")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .background(LinearGradient(colors: [WellPayTheme.accent, WellPayTheme.accent.opacity(0.72)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 14))
                }
                .disabled(displayNameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || data.isLoading)
            }

            Button(role: .destructive) {
                Task { await auth.signOut() }
            } label: {
                Label("Выйти из аккаунта", systemImage: "rectangle.portrait.and.arrow.right")
                    .frame(maxWidth: .infinity)
                    .padding(17)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
            }
            Spacer()
        }
        .padding(22)
    }

    private func screenTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(size: 28, weight: .semibold))
            Text(subtitle).font(.subheadline).foregroundStyle(WellPayTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func emptyState(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundStyle(WellPayTheme.muted)
            Text(title).font(.headline)
            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(WellPayTheme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(WellPayTheme.stroke))
    }

    private var tabBar: some View {
        HStack {
            tab("house.fill", title: "Главная", index: 0)
            Spacer()
            tab("creditcard", title: "Карты", index: 1)
            Spacer()
            tab("clock", title: "История", index: 2)
            Spacer()
            tab("person", title: "Профиль", index: 3)
        }
        .padding(.horizontal, 25)
        .padding(.top, 13)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(WellPayTheme.stroke).frame(height: 1) }
    }

    private func tab(_ icon: String, title: String, index: Int) -> some View {
        Button {
            selectedTab = index
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 18))
                Text(title).font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(selectedTab == index ? .white : WellPayTheme.muted)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background {
                if selectedTab == index {
                    Capsule().fill(WellPayTheme.accent.opacity(0.22))
                        .overlay(Capsule().stroke(WellPayTheme.accent.opacity(0.28)))
                }
            }
        }
    }
}


private struct TransactionDetailView: View {
    let transaction: WellPayTransaction
    @Environment(\.dismiss) private var dismiss

    private var statusTitle: String {
        switch transaction.status {
        case "posted": return "Выполнено"
        case "pending": return "В обработке"
        case "failed": return "Отклонено"
        case "reversed": return "Возвращено"
        default: return transaction.status.capitalized
        }
    }

    private var categoryTitle: String {
        switch transaction.category {
        case "payment": return "Оплата"
        case "transfer": return "Перевод"
        case "top_up": return "Пополнение"
        case "refund": return "Возврат"
        default: return transaction.category.capitalized
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                VStack(spacing: 10) {
                    Image(systemName: transaction.direction == "incoming" ? "arrow.down.left" : "arrow.up.right")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(WellPayTheme.accentLight)
                        .frame(width: 58, height: 58)
                        .background(WellPayTheme.accent.opacity(0.16), in: Circle())
                    Text("\(transaction.direction == "incoming" ? "+" : "−")\(transaction.formattedAmount)")
                        .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
                    Text(statusTitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(WellPayTheme.muted)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 12)

                VStack(spacing: 0) {
                    detailRow("Получатель / отправитель", value: transaction.merchantName ?? "Не указан")
                    Divider().overlay(WellPayTheme.stroke)
                    detailRow("Тип операции", value: categoryTitle)
                    Divider().overlay(WellPayTheme.stroke)
                    detailRow("Направление", value: transaction.direction == "incoming" ? "Входящая" : "Исходящая")
                    Divider().overlay(WellPayTheme.stroke)
                    detailRow("Дата и время", value: transaction.createdAt.formatted(date: .long, time: .shortened))
                    if let description = transaction.description, !description.isEmpty {
                        Divider().overlay(WellPayTheme.stroke)
                        detailRow("Описание", value: description)
                    }
                    Divider().overlay(WellPayTheme.stroke)
                    detailRow("ID операции", value: transaction.id.uuidString)
                }
                .padding(.horizontal, 16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                Spacer(minLength: 0)
            }
            .padding(22)
            .background(WellPayTheme.background.ignoresSafeArea())
            .foregroundStyle(.white)
            .navigationTitle("Детали операции")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") { dismiss() }
                        .foregroundStyle(WellPayTheme.accentLight)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func detailRow(_ title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text(title)
                .font(.caption)
                .foregroundStyle(WellPayTheme.muted)
            Spacer(minLength: 8)
            Text(value)
                .font(.subheadline)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
        .padding(.vertical, 13)
    }
}
