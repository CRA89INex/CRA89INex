import SwiftUI
import UIKit
import UserNotifications
import IntentionCore

/// EINSTELLUNGEN (§5.3): everything the app can be adjusted by, without
/// ever adding streaks, scores, or reminders about "missed" sessions.
struct SettingsView: View {
    @AppStorage("defaultMode") private var defaultModeRawValue = EntryMode.fokus.rawValue
    @AppStorage(FokusSettings.sessionLengthKey) private var fokusSessionLengthMinutes = FokusSettings.defaultSessionLengthMinutes
    @AppStorage(FokusSettings.firstCheckInKey) private var fokusFirstCheckInMinutes = FokusSettings.defaultFirstCheckInMinutes
    @AppStorage(FokusSettings.secondCheckInKey) private var fokusSecondCheckInMinutes = FokusSettings.defaultSecondCheckInMinutes
    @AppStorage(FokusSettings.windupLeadKey) private var fokusWindupLeadMinutes = FokusSettings.defaultWindupLeadMinutes
    @State private var notificationsAuthorized: Bool?

    var body: some View {
        NavigationStack {
            ZStack {
                PunktPalette.background.ignoresSafeArea()

                List {
                    Section {
                        Button("Wie funktioniert's?") {
                            NotificationCenter.default.post(name: .showTutorial, object: nil)
                        }
                    }

                    Section("Standard-Modus") {
                        Picker("Modus", selection: $defaultModeRawValue) {
                            ForEach(EntryMode.allCases) { mode in
                                Text(mode.title).tag(mode.rawValue)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    Section {
                        Stepper(
                            "Sitzungslänge: \(Int(fokusSessionLengthMinutes)) min",
                            value: $fokusSessionLengthMinutes,
                            in: 15...180,
                            step: 5
                        )
                        Stepper(
                            "Erste Erinnerung: \(Int(fokusFirstCheckInMinutes)) min",
                            value: $fokusFirstCheckInMinutes,
                            in: 5...150,
                            step: 5
                        )
                        Stepper(
                            "Zweite Erinnerung: \(Int(fokusSecondCheckInMinutes)) min",
                            value: $fokusSecondCheckInMinutes,
                            in: 5...150,
                            step: 5
                        )
                        Stepper(
                            "Hinweis vor Ende: \(Int(fokusWindupLeadMinutes)) min",
                            value: $fokusWindupLeadMinutes,
                            in: 1...15,
                            step: 1
                        )
                    } header: {
                        Text("Fokus")
                    } footer: {
                        Text("Die beiden Erinnerungen zählen ab Sitzungsbeginn. Der Hinweis vor Ende ist rein informativ — kein Check-in, keine Antwort nötig.")
                    }

                    Section("Benachrichtigungen") {
                        HStack {
                            Text("Check-ins")
                            Spacer()
                            Text(notificationsStatusText)
                                .foregroundStyle(PunktPalette.textSecondary)
                        }
                        Button("Systemeinstellungen öffnen") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                    }

                    Section {
                        Text("Kein Ton. Keine Streaks. Keine Bewertung. Diese App zählt nichts, außer der Zeit unter deiner erklärten Intention.")
                            .font(.footnote)
                            .foregroundStyle(PunktPalette.textSecondary)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Einstellungen")
        }
        .task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            notificationsAuthorized = settings.authorizationStatus == .authorized
        }
    }

    private var notificationsStatusText: String {
        switch notificationsAuthorized {
        case .some(true): return "aktiv"
        case .some(false): return "nicht erlaubt"
        case .none: return "…"
        }
    }
}
