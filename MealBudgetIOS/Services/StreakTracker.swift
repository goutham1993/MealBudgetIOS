//
//  StreakTracker.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import SwiftData
import Combine

@MainActor
class StreakTracker: ObservableObject {
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    
    private let repository: MealRepository
    
    init(repository: MealRepository) {
        self.repository = repository
        calculateStreaks()
    }
    
    func calculateStreaks() {
        let allMeals = repository.getAllMeals()
        let calendar = Calendar.current
        
        // Get unique dates with meals
        let datesWithMeals = Set(allMeals.map { calendar.startOfDay(for: $0.datetime) })
        let sortedDates = datesWithMeals.sorted(by: >) // Most recent first
        
        guard !sortedDates.isEmpty else {
            currentStreak = 0
            longestStreak = 0
            return
        }
        
        // Calculate current streak (consecutive days from today backwards)
        let today = calendar.startOfDay(for: Date())
        var streak = 0
        var checkDate = today
        
        // If today has meals, start counting from today
        // Otherwise, start from yesterday
        if !sortedDates.contains(today) {
            checkDate = calendar.date(byAdding: .day, value: -1, to: today)!
        }
        
        while sortedDates.contains(checkDate) {
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
        }
        
        currentStreak = streak
        
        // Calculate longest streak
        var longestStreakCount = 0
        var currentStreakCount = 1
        
        for i in 0..<sortedDates.count {
            if i == 0 {
                currentStreakCount = 1
            } else {
                let previousDate = sortedDates[i - 1]
                let currentDate = sortedDates[i]
                
                if let daysBetween = calendar.dateComponents([.day], from: currentDate, to: previousDate).day,
                   daysBetween == 1 {
                    // Consecutive day
                    currentStreakCount += 1
                } else {
                    // Streak broken
                    longestStreakCount = max(longestStreakCount, currentStreakCount)
                    currentStreakCount = 1
                }
            }
        }
        
        longestStreak = max(longestStreakCount, currentStreakCount)
        
        // Check for streak milestone notifications
        NotificationService.shared.checkAndNotifyStreak(currentStreak: currentStreak)
    }
    
    func refresh() {
        calculateStreaks()
    }
}


