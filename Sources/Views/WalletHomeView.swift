import SwiftUI

struct WalletHomeView: View {
    @Environment(AuthStore.self) private var auth
    @State private var selectedTab = 0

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
    }

    private var homeScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 26) {
                header
                cardView
                paymentNotice
                activity
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("WELL PAY")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                Text("Твой кошелёк")
                    .font(.system(size: 25, weight: .semibold))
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

    private var cardView: some View {
        VStack(alignment: .leading, spacing: 28) {
            HStack {
                Text("МИР")
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .tracking(2)
                Spacer()
                Image(systemName: "wave.3.right").font(.title2)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("ДЕМО-КАРТА")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.55))
                Text("••••  ••••  ••••  ••••")
                    .font(.system(size: 20, weight: .medium, design: .rounded))
                    .tracking(1)
            }
            HStack {
                Text("WELL PAY")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(2)
                Spacer()
                Text("НЕ ПОДКЛЮЧЕНА")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(LinearGradient(colors: [Color(white: 0.22), Color(white: 0.07), Color(white: 0.13)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(alignment: .topTrailing) {
                    Circle().fill(.white.opacity(0.08)).frame(width: 170).blur(radius: 20).offset(x: 35, y: -55)
                }
        }
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(0.22)))
        .shadow(color: .black.opacity(0.35), radius: 25, y: 14)
    }

    private var paymentNotice: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "wave.3.right")
                Text("Бесконтактная оплата").fontWeight(.semibold)
                Spacer()
                Text("В РАЗРАБОТКЕ")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.1), in: Capsule())
            }
            Text("Настоящая оплата появится только после подключения банка-партнёра и получения разрешений Apple.")
                .font(.footnote)
                .foregroundStyle(WellPayTheme.muted)
            Label("Платёжная функция пока недоступна", systemImage: "lock.fill")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(15)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 15))
                .foregroundStyle(WellPayTheme.muted)
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(WellPayTheme.stroke))
    }

    private var activity: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Последние операции").font(.title3.weight(.semibold))
            emptyState(icon: "clock", title: "Пока нет операций", subtitle: "История появится после подключения банковского сервиса.")
        }
    }

    private var cardsScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                screenTitle("Мои карты", subtitle: "Карты и способы оплаты")
                cardView
                emptyState(icon: "plus.circle", title: "Добавление карт скоро появится", subtitle: "Подключение будет проходить через безопасный сценарий банка. Мы не просим вводить полный номер карты или CVV в Well Pay.")
            }
            .padding(22)
        }
    }

    private var historyScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                screenTitle("История", subtitle: "Все операции в одном месте")
                emptyState(icon: "clock.arrow.circlepath", title: "История пока пуста", subtitle: "Операции появятся здесь после подключения платёжного партнёра.")
            }
            .padding(22)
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
                    Text("Аккаунт Well Pay").font(.headline)
                    Text("Вход выполнен по номеру телефона").font(.caption).foregroundStyle(WellPayTheme.muted)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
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
        }
    }
}
