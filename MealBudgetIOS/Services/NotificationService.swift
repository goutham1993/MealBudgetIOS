//
//  NotificationService.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import UserNotifications
import Combine

@MainActor
class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    @Published var isDailyRemindersEnabled: Bool = false {
        didSet {
            UserDefaults.standard.set(isDailyRemindersEnabled, forKey: "dailyRemindersEnabled")
            if isDailyRemindersEnabled {
                scheduleDailyReminder()
            } else {
                cancelDailyReminder()
            }
        }
    }
    
    @Published var dailyReminderTime: Date = Date() {
        didSet {
            UserDefaults.standard.set(dailyReminderTime, forKey: "dailyReminderTime")
            if isDailyRemindersEnabled {
                scheduleDailyReminder()
            }
        }
    }
    
    @Published var isStreakNotificationsEnabled: Bool = false {
        didSet {
            UserDefaults.standard.set(isStreakNotificationsEnabled, forKey: "streakNotificationsEnabled")
        }
    }
    
    private let dailyReminderIdentifier = "dailyMealReminder"
    
    private init() {
        // Load saved preferences
        let savedDailyReminders = UserDefaults.standard.bool(forKey: "dailyRemindersEnabled")
        let savedStreakNotifications = UserDefaults.standard.bool(forKey: "streakNotificationsEnabled")
        
        // Load saved time or default to 9 PM
        var initialTime = Date()
        if let savedTime = UserDefaults.standard.object(forKey: "dailyReminderTime") as? Date {
            initialTime = savedTime
        } else {
            var components = DateComponents()
            components.hour = 21 // 9 PM
            components.minute = 0
            initialTime = Calendar.current.date(from: components) ?? Date()
        }
        
        // Initialize properties directly to avoid triggering didSet during init
        // We'll use a flag to prevent scheduling during initialization
        _isDailyRemindersEnabled = Published(wrappedValue: savedDailyReminders)
        _isStreakNotificationsEnabled = Published(wrappedValue: savedStreakNotifications)
        _dailyReminderTime = Published(wrappedValue: initialTime)
        
        requestAuthorization()
        
        // Schedule reminder if enabled (after init completes)
        if savedDailyReminders {
            Task { @MainActor in
                scheduleDailyReminder()
            }
        }
    }
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification authorization error: \(error.localizedDescription)")
            }
        }
    }
    
    func scheduleDailyReminder() {
        cancelDailyReminder()
        
        guard isDailyRemindersEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Meal Reminder"
        content.body = "Don't forget to log your meals today!"
        content.sound = .default
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: dailyReminderTime)
        
        var dateComponents = DateComponents()
        dateComponents.hour = components.hour
        dateComponents.minute = components.minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: dailyReminderIdentifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling daily reminder: \(error.localizedDescription)")
            }
        }
    }
    
    func cancelDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [dailyReminderIdentifier])
    }
    
    func checkAndNotifyStreak(currentStreak: Int) {
        guard isStreakNotificationsEnabled else { return }
        
        // Milestone thresholds
        let milestones = [7, 14, 30, 60, 90, 100]
        
        if milestones.contains(currentStreak) {
            sendStreakNotification(streak: currentStreak)
        }
    }
    
    private func sendStreakNotification(streak: Int) {
        let content = UNMutableNotificationContent()
        content.title = "🎉 Streak Milestone!"
        
        var body = ""
        switch streak {
        case 7:
            body = "Amazing! You've logged meals for 7 days in a row! Keep it up!"
        case 14:
            body = "Incredible! 14 days of consistent meal logging! You're on fire! 🔥"
        case 30:
            body = "Outstanding! 30 days of meal tracking! You're building great habits!"
        case 60:
            body = "Wow! 60 days of meal logging! Your dedication is inspiring!"
        case 90:
            body = "Exceptional! 90 days of consistent tracking! You're a meal logging champion!"
        case 100:
            body = "Legendary! 100 days of meal logging! This is incredible dedication!"
        default:
            body = "Congratulations on your \(streak) day streak! Keep going!"
        }
        
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "streak_\(streak)", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending streak notification: \(error.localizedDescription)")
            }
        }
    }
}


