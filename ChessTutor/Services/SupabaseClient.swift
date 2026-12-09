import Foundation
import Security

/// Supabase project settings, injected at build time from the untracked Config/Local.xcconfig.
enum SupabaseConfig {
    private static func value(_ key: String) -> String {
        let v = (Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return v.hasPrefix("$(") ? "" : v   // unresolved build variable
    }
    static var host: String { value("SupabaseHost") }
    static var anonKey: String { value("SupabaseAnonKey") }
    static var isConfigured: Bool { !host.isEmpty && !anonKey.isEmpty }
}

struct APIError: LocalizedError {
    let message: String
    let status: Int
    var errorDescription: String? { message }
}

/// Minimal REST client for Supabase Auth (GoTrue) and PostgREST. No third-party dependencies.
enum SupabaseHTTP {
    static func send(path: String, method: String = "GET", query: [URLQueryItem] = [],
                     body: Data? = nil, token: String? = nil, headers: [String: String] = [:]) async throws -> Data {
        guard SupabaseConfig.isConfigured else { throw APIError(message: tr("Account service is not configured."), status: 0) }
        var comps = URLComponents()
        comps.scheme = "https"; comps.host = SupabaseConfig.host; comps.path = path
        comps.queryItems = query.isEmpty ? nil : query
        guard let url = comps.url else { throw APIError(message: tr("Invalid request."), status: 0) }
        var req = URLRequest(url: url, timeoutInterval: 20)
        req.httpMethod = method
        req.httpBody = body
        req.setValue(SupabaseConfig.anonKey, forHTTPHeaderField: "apikey")
        req.setValue("Bearer " + (token ?? SupabaseConfig.anonKey), forHTTPHeaderField: "Authorization")
        if body != nil { req.setValue("application/json", forHTTPHeaderField: "Content-Type") }
        for (k, v) in headers { req.setValue(v, forHTTPHeaderField: k) }
        let data: Data, resp: URLResponse
        do { (data, resp) = try await URLSession.shared.data(for: req) }
        catch { throw APIError(message: tr("No connection. Check your internet and try again."), status: -1) }
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(code) else { throw APIError(message: serverMessage(data, code), status: code) }
        return data
    }

    private static func serverMessage(_ data: Data, _ code: Int) -> String {
        if let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            for key in ["msg", "error_description", "message", "error"] {
                if let s = obj[key] as? String, !s.isEmpty { return friendly(s) }
            }
        }
        return trf("Request failed (%d).", code)
    }

    /// Maps the most common GoTrue messages to localised text; unknown ones pass through.
    private static func friendly(_ s: String) -> String {
        let l = s.lowercased()
        if l.contains("invalid login credentials") { return tr("Wrong email or password.") }
        if l.contains("already registered") || l.contains("already been registered") { return tr("This email is already registered.") }
        if l.contains("email not confirmed") { return tr("Please confirm your email first. Check your inbox.") }
        if l.contains("password") && l.contains("at least") { return tr("Password is too short (minimum 6 characters).") }
        if l.contains("rate limit") || l.contains("security purposes") { return tr("Too many attempts. Please wait a minute.") }
        if l.contains("invalid") && l.contains("email") { return tr("Please enter a valid email address.") }
        return s
    }
}

/// Stores the auth session in the iOS Keychain (never in UserDefaults or the repo).
enum Keychain {
    private static let service = Bundle.main.bundleIdentifier ?? "com.iktex.ChessTutor"
    private static func query(_ account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
    }
    static func save(_ data: Data, account: String) {
        SecItemDelete(query(account) as CFDictionary)
        var q = query(account)
        q[kSecValueData as String] = data
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(q as CFDictionary, nil)
    }
    static func load(account: String) -> Data? {
        var q = query(account)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        return SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess ? out as? Data : nil
    }
    static func delete(account: String) { SecItemDelete(query(account) as CFDictionary) }
}
