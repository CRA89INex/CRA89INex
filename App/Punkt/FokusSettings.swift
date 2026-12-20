import Foundation

/// Fokus's check-in schedule and session length, configurable in
/// Einstellungen (not on the Fokus start screen itself, by design — see
/// `SettingsView`). Backed by plain `UserDefaults.standard`, matching the
/// existing `defaultMode`/`hasSeenTutorial` `@AppStorage` keys elsewhere.
enum FokusSettings {
    static let sessionLengthKey = "fokusSessionLengthMinutes"
    static let firstCheckInKey = "fokusFirstCheckInMinutes"
    static let secondCheckInKey = "fokusSecondCheckInMinutes"
    static let windupLeadKey = "fokusWindupLeadMinutes"

    static let defaultSessionLengthMinutes: Double = 90
    static let defaultFirstCheckInMinutes: Double = 25
    static let defaultSecondCheckInMinutes: Double = 40
    static let defaultWindupLeadMinutes: Double = 5

    /// `UserDefaults.double(forKey:)` reads 0 for a key that was never
    /// written (e.g. Settings was never opened) — `@AppStorage`'s own
    /// default only lives in SettingsView's property declaration, so it
    /// isn't visible here. Falling back to the same default keeps both
    /// readers in sync without requiring Settings to be opened first.
    private static func storedMinutes(_ key: String, default value: Double) -> Double {
        let stored = UserDefaults.standard.double(forKey: key)
        return stored > 0 ? stored : value
    }

    static var sessionLengthMinutes: Double {
        storedMinutes(sessionLengthKey, default: defaultSessionLengthMinutes)
    }

    static var firstCheckInMinutes: Double {
        storedMinutes(firstCheckInKey, default: defaultFirstCheckInMinutes)
    }

    static var secondCheckInMinutes: Double {
        storedMinutes(secondCheckInKey, default: defaultSecondCheckInMinutes)
    }

    static var windupLeadMinutes: Double {
        storedMinutes(windupLeadKey, default: defaultWindupLeadMinutes)
    }

    /// Passed straight into `SessionEngine.startSession(fokusCheckInOffsets:)`.
    static var checkInOffsets: [TimeInterval] {
        [firstCheckInMinutes * 60, secondCheckInMinutes * 60]
    }

    /// Where the passive "5 min before end" notice fires, as an offset
    /// from session start — consumed by `SessionStore`.
    static var windupOffset: TimeInterval {
        max(0, (sessionLengthMinutes - windupLeadMinutes) * 60)
    }
}
