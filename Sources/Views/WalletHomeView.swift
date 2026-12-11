import SwiftUI

struct WalletHomeView: View {
    @Environment(AuthStore.self) private var auth
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            WellPayTheme.background.ignoresSafeArea()
            VStack(spacing: 0) {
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
                tabBar
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("WELL PAY")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                Text("Добро пожаловать")
                    .font(.system(size: 25, weight: .semibold))
            }
            Spacer()
            Button {
                selectedTab = 3
            } label: {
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
                Image(systemName: "wave.3.right")
                    .font(.title2)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Основная карта")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.65))
                Text("••••  ••••  ••••  4821")
                    .font(.system(size: 20, weight: .medium, design: .rounded))
                    .tracking(1)
            }
            HStack {
                Text("WELL PAY")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(2)
                Spacer()
                Text("КАРТА НЕ ПОДКЛЮЧЕНА")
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
                Text("Бесконтактная оплата")
                    .fontWeight(.semibold)
                Spacer()
                Text("СКОРО")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.1), in: Capsule())
            }
            Text("Подключение оплаты появится после одобрения Apple и интеграции с банком-партнёром.")
                .font(.footnote)
                .foregroundStyle(WellPayTheme.muted)
            Button {} label: {
                Text("Оплата пока недоступна")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(15)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 15))
            }
            .disabled(true)
            .foregroundStyle(WellPayTheme.muted)
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(WellPayTheme.stroke))
    }

    private var activity: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Последние операции").font(.title3.weight(.semibold))
                Spacer()
                Text("Все").font(.footnote).foregroundStyle(WellPayTheme.muted)
            }
            VStack(spacing: 0) {
                activityRow("Карта ещё не добавлена", subtitle: "Здесь появится история операций", icon: "clock")
            }
            .padding(.horizontal, 16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(WellPayTheme.stroke))
        }
    }

    private func activityRow(_ title: String, subtitle: String, icon: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.weight(.medium))
                Text(subtitle).font(.caption).foregroundStyle(WellPayTheme.muted)
            }
            Spacer()
        }
        .padding(.vertical, 14)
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
