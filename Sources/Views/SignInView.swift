import SwiftUI

struct SignInView: View {
    @Environment(AuthStore.self) private var auth
    @State private var phone = ""
    @State private var code = ""

    private var russianPhone: String? {
        let digits = phone.filter(\.isNumber)
        let nationalNumber: String
        if digits.count == 10 {
            nationalNumber = digits
        } else if digits.count == 11, digits.first == "8" || digits.first == "7" {
            nationalNumber = String(digits.dropFirst())
        } else {
            return nil
        }

        guard nationalNumber.count == 10, nationalNumber.first == "9" else { return nil }
        return "+7" + nationalNumber
    }

    private var isCodeStep: Bool {
        auth.pendingPhone != nil
    }

    var body: some View {
        ZStack {
            background

            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    Spacer(minLength: 42)

                    WellPayBrandLockup(markSize: 78)

                    VStack(alignment: .leading, spacing: 22) {
                        VStack(alignment: .leading, spacing: 7) {
                            Text(isCodeStep ? "Проверь свой номер" : "Добро пожаловать")
                                .font(.system(size: 27, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                            Text(isCodeStep
                                 ? "Мы отправили код подтверждения на номер\n\(auth.pendingPhone ?? "")"
                                 : "Войди по российскому номеру телефона — это займёт всего пару секунд.")
                                .font(.system(size: 14))
                                .foregroundStyle(WellPayTheme.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        VStack(spacing: 13) {
                            if !isCodeStep {
                                phoneInputField
                                    .textContentType(.telephoneNumber)
                                Text("Регистрация доступна только с российского мобильного номера (+7 9XX).")
                                    .font(.system(size: 11))
                                    .foregroundStyle(WellPayTheme.muted)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                primaryButton("Продолжить", disabled: russianPhone == nil) {
                                    guard let russianPhone else { return }
                                    Task { await auth.sendCode(to: russianPhone) }
                                }
                            } else {
                                inputField("Код из SMS", text: $code, symbol: "lock")
                                    .keyboardType(.numberPad)
                                    .textContentType(.oneTimeCode)
                                primaryButton("Подтвердить", disabled: code.count < 4) {
                                    Task { await auth.verifyCode(code) }
                                }
                                Button {
                                    auth.clearPendingPhone()
                                    code = ""
                                } label: {
                                    HStack(spacing: 7) {
                                        Image(systemName: "arrow.left")
                                        Text("Изменить номер")
                                    }
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(WellPayTheme.accentLight)
                                    .frame(maxWidth: .infinity)
                                    .padding(.top, 5)
                                }
                            }
                        }

                        if let message = auth.message {
                            HStack(alignment: .top, spacing: 9) {
                                Image(systemName: "info.circle.fill")
                                    .foregroundStyle(WellPayTheme.accentLight)
                                Text(message)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.white.opacity(0.78))
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .padding(13)
                            .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(WellPayTheme.stroke))
                        }
                    }
                    .padding(22)
                    .background {
                        RoundedRectangle(cornerRadius: 27, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay {
                                RoundedRectangle(cornerRadius: 27, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [.white.opacity(0.075), .white.opacity(0.015)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 27, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [WellPayTheme.accentLight.opacity(0.35), .white.opacity(0.07)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(color: .black.opacity(0.28), radius: 28, y: 16)

                    HStack(spacing: 7) {
                        Image(systemName: "lock.shield")
                            .foregroundStyle(WellPayTheme.accentLight)
                        Text("Защищённый вход по SMS")
                            .foregroundStyle(WellPayTheme.muted)
                    }
                    .font(.system(size: 11, weight: .medium))

                    Text("Продолжая, вы соглашаетесь с условиями использования и политикой конфиденциальности.")
                        .font(.system(size: 10))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(WellPayTheme.muted.opacity(0.75))
                        .padding(.horizontal, 18)
                        .padding(.bottom, 30)
                }
                .padding(.horizontal, 22)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.035, green: 0.025, blue: 0.075),
                    WellPayTheme.background,
                    Color(red: 0.025, green: 0.035, blue: 0.065)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(WellPayTheme.accent.opacity(0.23))
                .frame(width: 260, height: 260)
                .blur(radius: 100)
                .offset(x: 145, y: -290)
            Circle()
                .fill(Color.blue.opacity(0.10))
                .frame(width: 220, height: 220)
                .blur(radius: 100)
                .offset(x: -150, y: 320)
        }
        .ignoresSafeArea()
    }

    private var phoneInputField: some View {
        HStack(spacing: 13) {
            Image(systemName: "phone")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(WellPayTheme.accentLight)
                .frame(width: 22)
            Text("+7")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            TextField("900 000-00-00", text: $phone)
                .font(.system(size: 15))
                .keyboardType(.numberPad)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(.white)
                .tint(WellPayTheme.accentLight)
                .onChange(of: phone) { _, newValue in
                    let digits = String(newValue.filter(\\.isNumber).prefix(10))
                    if digits != newValue { phone = digits }
                }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.10)))
    }

    private func inputField(_ title: String, text: Binding<String>, symbol: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(WellPayTheme.accentLight)
                .frame(width: 22)
            TextField(title, text: text)
                .font(.system(size: 15))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(.white)
                .tint(WellPayTheme.accentLight)
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.10)))
    }

    private func primaryButton(
        _ title: String,
        disabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Spacer()
                if auth.isLoading {
                    ProgressView().tint(.white)
                }
                Text(auth.isLoading ? "Подождите..." : title)
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [WellPayTheme.accentLight, WellPayTheme.accent, Color(red: 0.36, green: 0.24, blue: 0.82)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.20)))
            .shadow(color: WellPayTheme.accent.opacity(0.32), radius: 15, y: 7)
        }
        .buttonStyle(.plain)
        .disabled(disabled || auth.isLoading)
        .opacity(disabled ? 0.48 : 1)
    }
}
