import SwiftUI

/// Sign in / create account form. Presented as a sheet.
struct AuthView: View {
    enum Mode: String, CaseIterable, Identifiable { case signIn, signUp; var id: String { rawValue } }

    @EnvironmentObject var account: AccountStore
    @AppStorage("onboarded") private var onboarded = false
    @Environment(\.dismiss) private var dismiss
    @State var mode: Mode = .signIn
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var busy = false
    @State private var error: String?
    @State private var info: String?
    @FocusState private var focus: Field?
    private enum Field { case name, email, password }

    private var valid: Bool {
        email.contains("@") && email.contains(".") && password.count >= 6
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("", selection: $mode) {
                        Text(tr("Sign in")).tag(Mode.signIn)
                        Text(tr("Create account")).tag(Mode.signUp)
                    }.pickerStyle(.segmented).listRowBackground(Color.clear)
                }
                Section {
                    if mode == .signUp {
                        TextField(tr("Display name (optional)"), text: $name)
                            .textContentType(.nickname).focused($focus, equals: .name)
                    }
                    TextField(tr("Email"), text: $email)
                        .textContentType(.emailAddress).keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .focused($focus, equals: .email)
                    SecureField(tr("Password (min. 6 characters)"), text: $password)
                        .textContentType(mode == .signUp ? .newPassword : .password)
                        .focused($focus, equals: .password)
                }
                if let error { Section { Text(error).foregroundStyle(.red).font(.footnote) } }
                if let info { Section { Text(info).foregroundStyle(.green).font(.footnote) } }
                Section {
                    Button { Task { await submit() } } label: {
                        HStack { Spacer(); if busy { ProgressView() } else { Text(mode == .signIn ? tr("Sign in") : tr("Create account")).bold() }; Spacer() }
                    }.disabled(!valid || busy)
                    if mode == .signIn {
                        Button(tr("Forgot password?")) { Task { await forgot() } }
                            .font(.footnote).disabled(!email.contains("@") || busy)
                    }
                }
                Section { Text(tr("Your progress is saved to your account and synced across devices.")).font(.footnote).foregroundStyle(.secondary) }
            }
            .navigationTitle(mode == .signIn ? tr("Sign in") : tr("Create account")).inlineTitle()
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(tr("Close")) { dismiss() } } }
            .onAppear { focus = .email }
        }
    }

    private func submit() async {
        busy = true; error = nil; info = nil
        defer { busy = false }
        let mail = email.trimmingCharacters(in: .whitespaces).lowercased()
        do {
            if mode == .signIn {
                try await account.signIn(email: mail, password: password)
                onboarded = true; dismiss()
            } else {
                switch try await account.signUp(email: mail, password: password, name: name) {
                case .signedIn: onboarded = true; dismiss()
                case .needsEmailConfirmation:
                    info = tr("Account created. We sent a confirmation link to your email. Confirm it, then sign in.")
                    mode = .signIn
                }
            }
        } catch { self.error = error.localizedDescription }
    }

    private func forgot() async {
        busy = true; error = nil; info = nil
        defer { busy = false }
        do {
            try await account.resetPassword(email: email.trimmingCharacters(in: .whitespaces).lowercased())
            info = tr("If this email has an account, a reset link was sent.")
        } catch { self.error = error.localizedDescription }
    }
}

/// Account section shown inside Settings.
struct AccountSection: View {
    @EnvironmentObject var account: AccountStore
    @State private var showAuth = false
    @State private var authMode: AuthView.Mode = .signIn
    @State private var confirmSignOut = false
    @State private var confirmDelete = false
    @State private var deleteError: String?

    var body: some View {
        Section(tr("Account")) {
            if !account.isAvailable {
                Label(tr("Account service is not configured."), systemImage: "exclamationmark.triangle").font(.footnote).foregroundStyle(.secondary)
            } else if let s = account.session {
                HStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill").font(.largeTitle).foregroundColor(.accentColor)
                    VStack(alignment: .leading) {
                        Text(s.name ?? s.email).font(.headline)
                        if s.name != nil { Text(s.email).font(.footnote).foregroundStyle(.secondary) }
                    }
                }
                HStack {
                    Label(syncText, systemImage: account.syncError == nil ? "icloud" : "exclamationmark.icloud")
                        .font(.footnote).foregroundColor(account.syncError == nil ? .secondary : .orange)
                    Spacer()
                    if account.syncing { ProgressView() }
                    else { Button(tr("Sync now")) { Task { await account.sync() } }.font(.footnote) }
                }
                Button(tr("Sign out")) { confirmSignOut = true }
                Button(tr("Delete account"), role: .destructive) { confirmDelete = true }
                if let deleteError { Text(deleteError).font(.footnote).foregroundStyle(.red) }
            } else {
                Label(tr("You are using Chess Tutor as a guest."), systemImage: "person.crop.circle").font(.footnote)
                Button(tr("Sign in")) { authMode = .signIn; showAuth = true }
                Button(tr("Create account")) { authMode = .signUp; showAuth = true }
            }
        }
        .sheet(isPresented: $showAuth) { AuthView(mode: authMode) }
        .confirmationDialog(tr("Sign out?"), isPresented: $confirmSignOut, titleVisibility: .visible) {
            Button(tr("Sign out")) { Task { await account.signOut() } }
        }
        .confirmationDialog(tr("Permanently delete your account and cloud progress? This cannot be undone."),
                            isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(tr("Delete account"), role: .destructive) {
                Task { do { try await account.deleteAccount(); deleteError = nil } catch { deleteError = error.localizedDescription } }
            }
        }
    }

    private var syncText: String {
        if let e = account.syncError { return e }
        if let d = account.lastSync { return trf("Synced %@", d.formatted(date: .omitted, time: .shortened)) }
        return tr("Not synced yet")
    }
}

/// First-launch screen: sign in, create an account, or continue as a guest.
struct WelcomeView: View {
    @AppStorage("onboarded") private var onboarded = false
    @State private var authMode: AuthView.Mode?

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "crown.fill").font(.system(size: 64)).foregroundColor(.accentColor)
            Text("Chess Tutor").font(.largeTitle.bold())
            Text(tr("Learn openings, tactics and checkmates. Save your progress to your account.")).multilineTextAlignment(.center).foregroundStyle(.secondary)
            Spacer()
            Button { authMode = .signUp } label: { Text(tr("Create account")).bold().frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent).controlSize(.large)
            Button { authMode = .signIn } label: { Text(tr("Sign in")).frame(maxWidth: .infinity) }
                .buttonStyle(.bordered).controlSize(.large)
            Button(tr("Continue as guest")) { onboarded = true }.padding(.top, 4)
        }
        .padding(28)
        .background(Color(.systemBackground).ignoresSafeArea())
        .sheet(item: $authMode) { AuthView(mode: $0) }
    }
}

extension AuthView.Mode: Hashable {}
