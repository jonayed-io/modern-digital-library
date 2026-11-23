# Android debug certificate

Created 2026-11-09. Public certificate fingerprints, not private keys.

Package: dev.modernlibrary.modern_digital_library
SHA-1: 78:F8:01:80:D3:2A:62:3C:50:92:8D:C5:0C:1F:11:E3:22:50:CB:4E
SHA-256: B6:DE:B1:0F:3B:D1:03:88:CA:0B:9D:E1:25:34:5F:1A:70:C6:84:9D:42:AD:E1:86:75:27:F3:BD:28:70:B5:9E

Project-local key: .local/android/debug.keystore; Gradle debug signing configuration points to it. Never delete/recreate casually: this changes the fingerprint. The standard Android debug password is intentionally non-secret; this key is for local testing only. Release signing remains unconfigured and requires a separate protected key.

Verified by keytool certificate inspection. Gradle signing report/APK certificate verification not yet run. SHA-1 registration confirmed by screenshot; refreshed JSON contains the matching Android OAuth client. SHA-256 registration reported by user. Google login is not yet tested end-to-end. Source backup deliberately excludes private signing keys; this debug key must be preserved locally.
