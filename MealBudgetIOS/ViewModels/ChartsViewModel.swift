//
//  ChartsViewModel.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import Combine

@MainActor
class ChartsViewModel: ObservableObject {
    private let repository: MealRepository
    @Published var selectedYear: Int
    @Published var selectedMonth: Int
    
    init(repository: MealRepository, year: Int, month: Int) {
        self.repository = repository
        self.selectedYear = year
        self.selectedMonth = month
    }
    
    // MARK: - Monthly Spending Trend (Last 12 Months)
    
    struct MonthlyData {
        let month: String
        let year: Int
        let monthNumber: Int
        let total: Double
    }
    
    var monthlySpendingTrend: [MonthlyData] {
        var data: [MonthlyData] = []
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        
        for i in 0..<12 {
            let date = calendar.date(byAdding: .month, value: -i, to: calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth))!)!
            let year = calendar.component(.year, from: date)
            let month = calendar.component(.month, from: date)
            
            let meals = repository.getMealsForMonth(year: year, month: month)
            let total = repository.getTotalSpent(for: meals)
            
            data.append(MonthlyData(
                month: formatter.string(from: date),
                year: year,
                monthNumber: month,
                total: total
            ))
        }
        
        return data.reversed()
    }
    
    // MARK: - Average Cost Per Meal (Last 12 Months)
    
    var averageCostPerMealTrend: [MonthlyData] {
        var data: [MonthlyData] = []
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        
        for i in 0..<12 {
            let date = calendar.date(byAdding: .month, value: -i, to: calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth))!)!
            let year = calendar.component(.year, from: date)
            let month = calendar.component(.month, from: date)
            
            let meals = repository.getMealsForMonth(year: year, month: month)
            let average = repository.getAveragePerMeal(for: meals)
            
            data.append(MonthlyData(
                month: formatter.string(from: date),
                year: year,
                monthNumber: month,
                total: average
            ))
        }
        
        return data.reversed()
    }
    
    // MARK: - Savings Comparison
    
    struct SavingsComparison {
        let currentMonth: Double
        let previousMonth: Double
        let difference: Double
    }
    
    var savingsComparison: SavingsComparison {
        let calendar = Calendar.current
        let currentMeals = repository.getMealsForMonth(year: selectedYear, month: selectedMonth)
        let currentTotal = repository.getTotalSpent(for: currentMeals)
        
        let previousMonthDate = calendar.date(byAdding: .month, value: -1, to: calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth))!)!
        let prevYear = calendar.component(.year, from: previousMonthDate)
        let prevMonth = calendar.component(.month, from: previousMonthDate)
        
        let previousMeals = repository.getMealsForMonth(year: prevYear, month: prevMonth)
        let previousTotal = repository.getTotalSpent(for: previousMeals)
        
        return SavingsComparison(
            currentMonth: currentTotal,
            previousMonth: previousTotal,
            difference: currentTotal - previousTotal
        )
    }
    
    // MARK: - Category Distribution
    
    struct CategoryData {
        let category: String
        let amount: Double
        let percentage: Double
    }
    
    var categoryDistribution: [CategoryData] {
        let meals = repository.getMealsForMonth(year: selectedYear, month: selectedMonth)
        let categoryGroups = Dictionary(grouping: meals) { $0.category ?? "Uncategorized" }
        let total = repository.getTotalSpent(for: meals)
        
        return categoryGroups.map { category, meals in
            let categoryTotal = repository.getTotalSpent(for: meals)
            let percentage = total > 0 ? (categoryTotal / total) * 100 : 0
            return CategoryData(
                category: category,
                amount: categoryTotal,
                percentage: percentage
            )
        }.sorted { $0.amount > $1.amount }
    }
    
    // MARK: - Weekday vs Weekend
    
    struct WeekdayWeekendData {
        let type: String
        let amount: Double
        let percentage: Double
    }
    
    var weekdayWeekendDistribution: [WeekdayWeekendData] {
        let meals = repository.getMealsForMonth(year: selectedYear, month: selectedMonth)
        let calendar = Calendar.current
        
        var weekdayMeals: [Meal] = []
        var weekendMeals: [Meal] = []
        
        for meal in meals {
            let weekday = calendar.component(.weekday, from: meal.datetime)
            if weekday == 1 || weekday == 7 {
                weekendMeals.append(meal)
            } else {
                weekdayMeals.append(meal)
            }
        }
        
        let weekdayTotal = repository.getTotalSpent(for: weekdayMeals)
        let weekendTotal = repository.getTotalSpent(for: weekendMeals)
        let total = weekdayTotal + weekendTotal
        
        return [
            WeekdayWeekendData(
                type: "Weekday",
                amount: weekdayTotal,
                percentage: total > 0 ? (weekdayTotal / total) * 100 : 0
            ),
            WeekdayWeekendData(
                type: "Weekend",
                amount: weekendTotal,
                percentage: total > 0 ? (weekendTotal / total) * 100 : 0
            )
        ]
    }
}


