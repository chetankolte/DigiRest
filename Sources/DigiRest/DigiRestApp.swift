import SwiftUI

@main
struct DigiRestApp: App {
    @StateObject private var reminderManager = ReminderManager()

    var body: some Scene {
        MenuBarExtra {
            MenuBarDashboard(manager: reminderManager)
        } label: {
            Label("DigiRest", systemImage: "eye")
        }
        .menuBarExtraStyle(.window)
    }
}
