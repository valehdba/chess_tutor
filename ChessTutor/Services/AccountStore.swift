import Foundation
import SwiftUI

extension Notification.Name {
    /// Posted after the user resets progress, so the cloud copy is overwritten instead of merged back.
    static let progressWasReset = Notification.Name("ct.progressWasReset")
    /// Posted after sync wrote merged progress into local storage.
    static let progressChangedExternally = Notification.Name("ct.progressChangedExternally")
}

struct AuthSession: Codable, Equatable {
    var accessToken: String
    var refreshToken: String
    var expiresAt: Date
    var userID: String
    var email: String
    var name: String?
}

/// What gets synced: finished lessons, solved puzzles and the Puzzle Rush record.
struct ProgressSnapshot: Equatable {
    var lessons: Set<String> = []
    var puzzles: Set<String> = []
    var rushBest = 0

    private static func ids(_ raw: String) -> Set<String> { Set(raw.split(separator: ",").map(String.init)) }

    static func local() -> ProgressSnapshot {
        let d = UserDefaults.standard
        return ProgressSnapshot(lessons: ids(d.string(forKey: "completedLessons") ?? ""),
                                puzzles: ids(d.string(forKey: "solvedPuzzles") ?? ""),
                                rushBest: d.integer(forKey: "rushBest"))
    }

    func writeLocal() {
        let d = UserDefaults.standard
        d.set(lessons.sorted().joined(separator: ","), forKey: "completedLessons")
        d.set(puzzles.sorted().joined(separator: ","), forKey: "solvedPuzzles")
        d.set(rushBest, forKey: "rushBest")
    }

    /// Progress only ever grows when merging: union of sets, best of the records.
    func merged(with o: ProgressSnapshot) -> ProgressSnapshot {
        ProgressSnapshot(lessons: lessons.union(o.lessons), puzzles: puzzles.union(o.puzzles), rushBest: max(rushBest, o.rushBest))
    }
}

private struct ProgressRow: Codable {
    var userId: String
    var lessonsDone: [String]
    var puzzlesDone: [String]
    var rushBest: Int
    enum CodingKeys: String, CodingKey {
        case userId = "user_id", lessonsDone = "lessons_done", puzzlesDone = "puzzles_done", rushBest = "rush_best"
    }
    var snapshot: ProgressSnapshot { ProgressSnapshot(lessons: Set(lessonsDone), puzzles: Set(puzzlesDone), rushBest: rushBest) }
}

private struct AuthResponse: Decodable {
    struct User: Decodable {
        struct Meta: Decodable { var displayName: String?
            enum CodingKeys: String, CodingKey { case displayName = "display_name" } }
        var id: String
        var email: String?
        var userMetadata: Meta?
        enum CodingKeys: String, CodingKey { case id, email, userMetadata = "user_metadata" }
    }
    var accessToken: String?
    var refreshToken: String?
    var expiresIn: Int?
    var user: User?
    enum CodingKeys: String, CodingKey { case accessToken = "access_token", refreshToken = "refresh_token", expiresIn = "expires_in", user }
}

enum SignUpResult { case signedIn, needsEmailConfirmation }

/// Account state (sign up / sign in / out / delete) and cloud sync of learning progress.
@MainActor
final class AccountStore: ObservableObject {
    @Published private(set) var session: AuthSession?
    @Published private(set) var syncing = false
    @Published private(set) var lastSync: Date?
    @Published private(set) var syncError: String?

    private static let keychainAccount = "session"
    private var lastSnapshot: ProgressSnapshot?
    private var overwriteNext = false
    private var pending: Task<Void, Never>?
    private var observers: [NSObjectProtocol] = []

    var isSignedIn: Bool { session != nil }
    var isAvailable: Bool { SupabaseConfig.isConfigured }

    init() {
        if let data = Keychain.load(account: Self.keychainAccount), let s = try? JSONDecoder().decode(AuthSession.self, from: data) {
            session = s
        }
        let nc = NotificationCenter.default
        observers.append(nc.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.scheduleSync(after: 2) }
        })
        observers.append(nc.addObserver(forName: .progressWasReset, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.overwriteNext = true; self?.scheduleSync(after: 0) }
        })
    }

    // MARK: Auth

    func signUp(email: String, password: String, name: String) async throws -> SignUpResult {
        var body: [String: Any] = ["email": email, "password": password]
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty { body["data"] = ["display_name": trimmed] }
        let data = try await SupabaseHTTP.send(path: "/auth/v1/signup", method: "POST",
                                               body: try JSONSerialization.data(withJSONObject: body))
        let resp = try JSONDecoder().decode(AuthResponse.self, from: data)
        guard resp.accessToken != nil else { return .needsEmailConfirmation }
        try adopt(resp, fallbackEmail: email)
        await sync()
        return .signedIn
    }

    func signIn(email: String, password: String) async throws {
        let body = try JSONSerialization.data(withJSONObject: ["email": email, "password": password])
        let data = try await SupabaseHTTP.send(path: "/auth/v1/token", method: "POST",
                                               query: [URLQueryItem(name: "grant_type", value: "password")], body: body)
        try adopt(try JSONDecoder().decode(AuthResponse.self, from: data), fallbackEmail: email)
        await sync()
    }

    func resetPassword(email: String) async throws {
        let body = try JSONSerialization.data(withJSONObject: ["email": email])
        _ = try await SupabaseHTTP.send(path: "/auth/v1/recover", method: "POST", body: body)
    }

    func signOut() async {
        if let token = session?.accessToken {
            _ = try? await SupabaseHTTP.send(path: "/auth/v1/logout", method: "POST", token: token)
        }
        clearSession()
    }

    /// Permanently deletes the account and its cloud data (local progress stays on the device).
    func deleteAccount() async throws {
        let token = try await accessToken()
        _ = try await SupabaseHTTP.send(path: "/rest/v1/rpc/delete_my_account", method: "POST",
                                        body: Data("{}".utf8), token: token)
        clearSession()
    }

    private func adopt(_ r: AuthResponse, fallbackEmail: String) throws {
        guard let at = r.accessToken, let rt = r.refreshToken, let user = r.user else {
            throw APIError(message: tr("Unexpected server response."), status: 0)
        }
        let s = AuthSession(accessToken: at, refreshToken: rt, expiresAt: Date().addingTimeInterval(Double(r.expiresIn ?? 3600)),
                            userID: user.id, email: user.email ?? fallbackEmail, name: user.userMetadata?.displayName)
        store(s)
    }

    private func store(_ s: AuthSession) {
        session = s
        if let data = try? JSONEncoder().encode(s) { Keychain.save(data, account: Self.keychainAccount) }
    }

    private func clearSession() {
        session = nil; lastSnapshot = nil; lastSync = nil; syncError = nil
        Keychain.delete(account: Self.keychainAccount)
    }

    /// A valid access token, refreshing it when it is about to expire.
    private func accessToken() async throws -> String {
        guard let s = session else { throw APIError(message: tr("You are not signed in."), status: 401) }
        if s.expiresAt > Date().addingTimeInterval(60) { return s.accessToken }
        do {
            let body = try JSONSerialization.data(withJSONObject: ["refresh_token": s.refreshToken])
            let data = try await SupabaseHTTP.send(path: "/auth/v1/token", method: "POST",
                                                   query: [URLQueryItem(name: "grant_type", value: "refresh_token")], body: body)
            try adopt(try JSONDecoder().decode(AuthResponse.self, from: data), fallbackEmail: s.email)
            return session?.accessToken ?? s.accessToken
        } catch let e as APIError where e.status == 400 || e.status == 401 {
            clearSession()   // refresh token revoked or expired: sign in again
            throw e
        }
    }

    // MARK: Sync

    func scheduleSync(after seconds: Double) {
        guard isSignedIn else { return }
        // Skip when nothing changed since the last sync (UserDefaults notifications are noisy).
        if seconds > 0, let last = lastSnapshot, last == ProgressSnapshot.local() { return }
        pending?.cancel()
        pending = Task { [weak self] in
            if seconds > 0 { try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000)) }
            guard !Task.isCancelled else { return }
            await self?.sync()
        }
    }

    func sync() async {
        guard let s = session, !syncing else { return }
        syncing = true
        defer { syncing = false }
        do {
            let token = try await accessToken()
            let local = ProgressSnapshot.local()
            let force = overwriteNext
            overwriteNext = false
            let remote = try await fetchRemote(userID: s.userID, token: token)
            let target = force ? local : local.merged(with: remote ?? ProgressSnapshot())
            if target != local {
                target.writeLocal()
                NotificationCenter.default.post(name: .progressChangedExternally, object: nil)
            }
            if target != remote { try await upsert(target, userID: s.userID, token: token) }
            lastSnapshot = target; lastSync = Date(); syncError = nil
        } catch {
            syncError = error.localizedDescription
        }
    }

    private func fetchRemote(userID: String, token: String) async throws -> ProgressSnapshot? {
        let data = try await SupabaseHTTP.send(path: "/rest/v1/progress", query: [
            URLQueryItem(name: "select", value: "user_id,lessons_done,puzzles_done,rush_best"),
            URLQueryItem(name: "user_id", value: "eq." + userID)], token: token)
        return try JSONDecoder().decode([ProgressRow].self, from: data).first?.snapshot
    }

    private func upsert(_ p: ProgressSnapshot, userID: String, token: String) async throws {
        let row = ProgressRow(userId: userID, lessonsDone: p.lessons.sorted(), puzzlesDone: p.puzzles.sorted(), rushBest: p.rushBest)
        _ = try await SupabaseHTTP.send(path: "/rest/v1/progress", method: "POST",
                                        query: [URLQueryItem(name: "on_conflict", value: "user_id")],
                                        body: try JSONEncoder().encode(row), token: token,
                                        headers: ["Prefer": "resolution=merge-duplicates,return=minimal"])
    }
}
