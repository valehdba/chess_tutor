import Foundation

extension UIStrings {
    /// Azerbaijani strings for the account / sync screens.
    static let account: [String: String] = [
        "Account": "Hesab", "Sign in": "Daxil ol", "Create account": "Qeydiyyatdan keç", "Sign out": "Çıxış",
        "Sign out?": "Hesabdan çıxılsın?", "Close": "Bağla", "Email": "E-poçt",
        "Display name (optional)": "Ad (ixtiyari)", "Password (min. 6 characters)": "Parol (ən azı 6 simvol)",
        "Forgot password?": "Parolu unutmusunuz?",
        "Continue as guest": "Qonaq kimi davam et",
        "You are using Chess Tutor as a guest.": "Chess Tutor-dan qonaq kimi istifadə edirsiniz.",
        "Your progress is saved to your account and synced across devices.": "İrəliləyişiniz hesabınızda saxlanılır və cihazlar arasında sinxronlaşır.",
        "Learn openings, tactics and checkmates. Save your progress to your account.": "Debütləri, taktikanı və matları öyrənin. İrəliləyişinizi hesabınızda saxlayın.",
        "Account created. We sent a confirmation link to your email. Confirm it, then sign in.": "Hesab yaradıldı. E-poçtunuza təsdiq linki göndərdik. Təsdiqləyin, sonra daxil olun.",
        "If this email has an account, a reset link was sent.": "Bu e-poçtla hesab varsa, parol sıfırlama linki göndərildi.",
        "Sync now": "İndi sinxronlaşdır", "Synced %@": "Sinxronlaşdı: %@", "Not synced yet": "Hələ sinxronlaşmayıb",
        "Delete account": "Hesabı sil",
        "Permanently delete your account and cloud progress? This cannot be undone.": "Hesabınız və buludakı irəliləyiş birdəfəlik silinsin? Bu geri qaytarıla bilməz.",
        "Account service is not configured.": "Hesab xidməti qurulmayıb.",
        "Invalid request.": "Yanlış sorğu.", "Request failed (%d).": "Sorğu uğursuz oldu (%d).",
        "No connection. Check your internet and try again.": "Bağlantı yoxdur. İnterneti yoxlayıb yenidən cəhd edin.",
        "Wrong email or password.": "E-poçt və ya parol yanlışdır.",
        "This email is already registered.": "Bu e-poçt artıq qeydiyyatdan keçib.",
        "Please confirm your email first. Check your inbox.": "Əvvəlcə e-poçtunuzu təsdiqləyin. Gələnlər qutusuna baxın.",
        "Password is too short (minimum 6 characters).": "Parol çox qısadır (minimum 6 simvol).",
        "Too many attempts. Please wait a minute.": "Çox cəhd edildi. Bir dəqiqə gözləyin.",
        "Please enter a valid email address.": "Düzgün e-poçt ünvanı daxil edin.",
        "Unexpected server response.": "Gözlənilməz server cavabı.", "You are not signed in.": "Daxil olmamısınız."
    ]
    static var az: [String: String] { base.merging(account) { $1 } }
}
