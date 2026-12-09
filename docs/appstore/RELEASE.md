# Release checklist

## Done in the repo
- [x] Bundle ID `com.iktex.ChessTutor`, version 1.0 (1), iPhone-only portrait, iOS 17+
- [x] 1024x1024 app icon without alpha channel
- [x] Privacy manifest (`ChessTutor/PrivacyInfo.xcprivacy`): data types, no tracking, UserDefaults reason
- [x] `ITSAppUsesNonExemptEncryption = NO` (HTTPS only)
- [x] In-app account deletion (Settings → Account), guest mode, no third-party SDKs
- [x] Metadata (EN/AZ), privacy policy text, 6.9" screenshots (1260x2736) in `docs/appstore/`
- [x] Release archive builds (`xcodebuild archive -configuration Release`)

## Needs the account owner
1. **Apple Developer Program** membership (paid). The current team is a free personal team: it can run on your own
   device but cannot create App Store provisioning profiles, so `-exportArchive` fails.
2. Create the app record in App Store Connect (bundle ID `com.iktex.ChessTutor`).
3. Host `docs/privacy-policy.md` at a public URL (e.g. GitHub Pages) and fill in the contact email in it.
4. Fill Support URL, Copyright, and the contact email placeholders in `metadata.md`.
5. Supabase: set up **custom SMTP** (Authentication → SMTP). The built-in mailer only delivers to team members
   and is heavily rate-limited, so other users would not receive confirmation or reset emails.
   Alternatively turn off "Confirm email".
6. Archive and upload from Xcode (Product → Archive → Distribute App → App Store Connect), or:
   `xcodebuild -exportArchive` with an `ExportOptions.plist` (method `app-store-connect`, your team ID).
7. Select the build in App Store Connect, add screenshots, answer the privacy questionnaire (see `metadata.md`), submit.
