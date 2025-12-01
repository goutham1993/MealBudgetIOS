//
//  SummaryViewModel.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import Combine

@MainActor
class SummaryViewModel: ObservableObject {
    private let repository: MealRepository
    let selectedYear: Int
    let selectedMonth: Int
    
    private var meals: [Meal] = []
    
    init(repository: MealRepository, year: Int, month: Int) {
        self.repository = repository
        self.selectedYear = year
        self.selectedMonth = month
        loadMeals()
    }
    
    func loadMeals() {
        meals = repository.getMealsForMonth(year: selectedYear, month: selectedMonth)
    }
    
    // MARK: - Overall Statistics
    
    var totalSpent: Double {
        repository.getTotalSpent(for: meals)
    }
    
    var totalMeals: Int {
        meals.count
    }
    
    var averagePerMeal: Double {
        repository.getAveragePerMeal(for: meals)
    }
    
    // MARK: - Weekday vs Weekend
    
    struct WeekdayWeekendSummary {
        let weekdayCount: Int
        let weekdayTotal: Double
        let weekdayAverage: Double
        let weekendCount: Int
        let weekendTotal: Double
        let weekendAverage: Double
    }
    
    var weekdayWeekendSummary: WeekdayWeekendSummary {
        let calendar = Calendar.current
        var weekdayMeals: [Meal] = []
        var weekendMeals: [Meal] = []
        
        for meal in meals {
            let weekday = calendar.component(.weekday, from: meal.datetime)
            // Saturday = 7, Sunday = 1
            if weekday == 1 || weekday == 7 {
                weekendMeals.append(meal)
            } else {
                weekdayMeals.append(meal)
            }
        }
        
        let weekdayTotal = repository.getTotalSpent(for: weekdayMeals)
        let weekendTotal = repository.getTotalSpent(for: weekendMeals)
        
        return WeekdayWeekendSummary(
            weekdayCount: weekdayMeals.count,
            weekdayTotal: weekdayTotal,
            weekdayAverage: weekdayMeals.isEmpty ? 0 : weekdayTotal / Double(weekdayMeals.count),
            weekendCount: weekendMeals.count,
            weekendTotal: weekendTotal,
            weekendAverage: weekendMeals.isEmpty ? 0 : weekendTotal / Double(weekendMeals.count)
        )
    }
    
    // MARK: - Category Summary
    
    struct CategorySummary {
        let category: String
        let count: Int
        let total: Double
        let percentage: Double
    }
    
    var categorySummaries: [CategorySummary] {
        let categoryGroups = Dictionary(grouping: meals) { $0.category ?? "Uncategorized" }
        let total = totalSpent
        
        return categoryGroups.map { category, meals in
            let categoryTotal = repository.getTotalSpent(for: meals)
            let percentage = total > 0 ? (categoryTotal / total) * 100 : 0
            return CategorySummary(
                category: category,
                count: meals.count,
                total: categoryTotal,
                percentage: percentage
            )
        }.sorted { $0.total > $1.total }
    }
    
    // MARK: - Place Summary
    
    struct PlaceSummary {
        let place: String
        let count: Int
        let total: Double
    }
    
    var placeSummaries: [PlaceSummary] {
        let placeGroups = Dictionary(grouping: meals.compactMap { meal -> (String, Meal)? in
            guard let location = meal.location, !location.isEmpty else { return nil }
            return (location, meal)
        }) { $0.0 }
        
        return placeGroups.map { place, tuples in
            let placeMeals = tuples.map { $0.1 }
            return PlaceSummary(
                place: place,
                count: placeMeals.count,
                total: repository.getTotalSpent(for: placeMeals)
            )
        }.sorted { $0.total > $1.total }
    }
    
    // MARK: - Notes Summary
    
    var mealsWithNotes: [Meal] {
        meals.filter { $0.notes != nil && !$0.notes!.isEmpty }
    }
    
    // MARK: - Outlier Meals
    
    func outlierMeals(threshold: Double = 50.0) -> [Meal] {
        meals.filter { $0.cost >= threshold }.sorted { $0.cost > $1.cost }
    }
}


