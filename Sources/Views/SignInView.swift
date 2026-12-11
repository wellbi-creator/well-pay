import SwiftUI

struct SignInView: View {
    @Environment(AuthStore.self) private var auth
    @State private var phone = ""
    @State private var code = ""

    var body: some View {
        ZStack {
            WellPayTheme.background.ignoresSafeArea()
            Circle()
                .fill(.white.opacity(0.07))
                .frame(width: 300, height: 300)
                .blur(radius: 90)
                .offset(x: 130, y: -300)

            VStack(alignment: .leading, spacing: 28) {
                Spacer()

                VStack(alignment: .leading, spacing: 8) {
                    Text("WELL")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .tracking(7)
                        .foregroundStyle(WellPayTheme.muted)
                    Text("PAY")
                        .font(.system(size: 54, weight: .bold, design: .rounded))
                        .tracking(3)
                    Text("Твой кошелёк. Твой контроль.")
                        .font(.system(size: 16))
                        .foregroundStyle(WellPayTheme.muted)
                }

                VStack(spacing: 14) {
                    if auth.pendingPhone == nil {
                        inputField("Номер телефона", text: $phone, symbol: "phone")
                            .keyboardType(.phonePad)
                        Button {
                            Task { await auth.sendCode(to: normalizedPhone) }
                        } label: {
                            actionLabel("Продолжить")
                        }
                        .disabled(normalizedPhone.count < 8 || auth.isLoading)
                    } else {
                        inputField("Код из SMS", text: $code, symbol: "lock")
                            .keyboardType(.numberPad)
                        Button {
                            Task { await auth.verifyCode(code) }
                        } label: {
                            actionLabel("Подтвердить")
                        }
                        .disabled(code.count < 4 || auth.isLoading)
                        Button("Изменить номер") {
                            auth.clearPendingPhone()
                            code = ""
                        }
                        .font(.footnote)
                        .foregroundStyle(WellPayTheme.muted)
                    }
                }

                if let message = auth.message {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(WellPayTheme.muted)
                }

                Text("Продолжая, вы подтверждаете согласие с условиями использования и политикой конфиденциальности.")
                    .font(.system(size: 11))
                    .foregroundStyle(WellPayTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()
                Spacer()
            }
            .padding(.horizontal, 26)
        }
    }

    private var normalizedPhone: String {
        phone.filter { $0.isNumber || $0 == "+" }
    }

    private func inputField(_ title: String, text: Binding<String>, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(WellPayTheme.muted)
            TextField(title, text: text)
                .textInputAutocapitalization(.never)
                .foregroundStyle(.white)
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(WellPayTheme.stroke))
    }

    private func actionLabel(_ title: String) -> some View {
        HStack {
            Text(title).fontWeight(.semibold)
            Spacer()
            Image(systemName: "arrow.right")
        }
        .foregroundStyle(.black)
        .padding(18)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18))
    }
}
