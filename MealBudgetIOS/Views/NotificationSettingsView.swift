//
//  NotificationSettingsView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData
import Combine

struct NotificationSettingsView: View {
    @ObservedObject private var notificationService = NotificationService.shared
    @StateObject private var streakTracker: StreakTracker
    @Environment(\.modelContext) private var modelContext
    
    init(modelContext: ModelContext) {
        let repository = MealRepository(modelContext: modelContext)
        _streakTracker = StateObject(wrappedValue: StreakTracker(repository: repository))
    }
    
    var body: some View {
        Form {
            Section {
                Toggle("Enable Daily Reminders", isOn: $notificationService.isDailyRemindersEnabled)
                
                if notificationService.isDailyRemindersEnabled {
                    DatePicker("Reminder Time", selection: $notificationService.dailyReminderTime, displayedComponents: .hourAndMinute)
                }
            } header: {
                Text("🔔 Daily Reminders")
            } footer: {
                Text("Get a daily notification reminding you to log your meals.")
            }
            
            Section {
                Toggle("Enable Streak Notifications", isOn: $notificationService.isStreakNotificationsEnabled)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("🔥 Current Streak")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(streakTracker.currentStreak) days")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    
                    HStack {
                        Text("⭐ Longest Streak")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(streakTracker.longestStreak) days")
                            .font(.headline)
                            .foregroundColor(.green)
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("🔥 Streak Tracking")
            } footer: {
                Text("Celebrate your meal logging milestones! You'll get notifications at 7, 14, 30, 60, 90, and 100 day streaks.")
            }
        }
        .navigationTitle("Notifications")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            streakTracker.refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("MealSaved"))) { _ in
            streakTracker.refresh()
        }
    }
}

