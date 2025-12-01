//
//  MealBudgetApp.swift
//  MealBudget
//
//  Created by goutham pajjuru on 11/10/25.
//

import SwiftUI
import SwiftData

@main
struct MealBudgetApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Meal.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    init() {
        // Initialize notification service and schedule daily reminders if enabled
        Task { @MainActor in
            let notificationService = NotificationService.shared
            if notificationService.isDailyRemindersEnabled {
                notificationService.scheduleDailyReminder()
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
