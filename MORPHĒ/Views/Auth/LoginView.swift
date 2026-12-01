import SwiftUI

// Login + Register on one screen (shown as a sheet).
struct LoginView: View {
    var reason: String = ""

    @EnvironmentObject var auth: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var isRegistering = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    MorpheLogo(size: 84)
                        .padding(.top, 24)
                    MorpheWordmark()

                    if !reason.isEmpty {
                        Text(reason)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    VStack(spacing: 12) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .morpheField()

                        SecureField("Password (min 6 characters)", text: $password)
                            .morpheField()
                    }

                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        Task { await submit() }
                    } label: {
                        Group {
                            if auth.isWorking {
                                ProgressView().tint(.white)
                            } else {
                                Text(isRegistering ? "Create account" : "Log in").bold()
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(.white)
                    }
                    .disabled(email.isEmpty || password.count < 6 || auth.isWorking)

                    Button(isRegistering ? "Already have an account? Log in"
                                         : "New here? Create an account") {
                        withAnimation { isRegistering.toggle() }
                        auth.errorMessage = nil
                    }
                    .font(.footnote)
                }
                .padding(24)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Not now") { dismiss() }
                }
            }
            // Close the sheet automatically after a successful login
            .onChange(of: auth.isLoggedIn) { _, loggedIn in
                if loggedIn { dismiss() }
            }
        }
    }

    private func submit() async {
        let cleanEmail = email.trimmingCharacters(in: .whitespaces)
        if isRegistering {
            await auth.register(email: cleanEmail, password: password)
        } else {
            await auth.signIn(email: cleanEmail, password: password)
        }
    }
}
