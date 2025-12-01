//
//  MealViewModel.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import SwiftUI
import SwiftData
import Combine

@MainActor
class MealViewModel: ObservableObject {
    @Published var meals: [Meal] = []
    @Published var selectedYear: Int
    @Published var selectedMonth: Int
    @Published var sortOption: SortOption = .dateDescending
    
    private let repository: MealRepository
    
    enum SortOption: String, CaseIterable {
        case amountAscending = "Amount: Low to High"
        case amountDescending = "Amount: High to Low"
        case dateAscending = "Date: Oldest First"
        case dateDescending = "Date: Newest First"
    }
    
    init(repository: MealRepository) {
        self.repository = repository
        let calendar = Calendar.current
        let now = Date()
        self.selectedYear = calendar.component(.year, from: now)
        self.selectedMonth = calendar.component(.month, from: now)
        loadMeals()
    }
    
    func loadMeals() {
        meals = repository.getMealsForMonth(year: selectedYear, month: selectedMonth)
        applySort()
    }
    
    func applySort() {
        switch sortOption {
        case .amountAscending:
            meals.sort { $0.cost < $1.cost }
        case .amountDescending:
            meals.sort { $0.cost > $1.cost }
        case .dateAscending:
            meals.sort { $0.datetime < $1.datetime }
        case .dateDescending:
            meals.sort { $0.datetime > $1.datetime }
        }
    }
    
    func deleteMeal(_ meal: Meal) {
        repository.delete(meal)
        loadMeals()
    }
    
    // MARK: - Summary Statistics
    
    var totalMeals: Int {
        meals.count
    }
    
    var totalAmount: Double {
        repository.getTotalSpent(for: meals)
    }
    
    var averagePerMeal: Double {
        repository.getAveragePerMeal(for: meals)
    }
    
    var savingsComparison: Double {
        let calendar = Calendar.current
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth))!)!
        let prevYear = calendar.component(.year, from: previousMonth)
        let prevMonth = calendar.component(.month, from: previousMonth)
        
        let previousMeals = repository.getMealsForMonth(year: prevYear, month: prevMonth)
        let previousTotal = repository.getTotalSpent(for: previousMeals)
        
        return totalAmount - previousTotal
    }
    
    var daysLeftInMonth: Int {
        let calendar = Calendar.current
        let now = Date()
        let currentYear = calendar.component(.year, from: now)
        let currentMonth = calendar.component(.month, from: now)
        
        if selectedYear == currentYear && selectedMonth == currentMonth {
            let endOfMonth = calendar.date(byAdding: .month, value: 1, to: calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth))!)!
            let daysLeft = calendar.dateComponents([.day], from: now, to: endOfMonth).day ?? 0
            return max(0, daysLeft)
        }
        return 0
    }
}


