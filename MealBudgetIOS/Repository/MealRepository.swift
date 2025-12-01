//
//  MealRepository.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import SwiftData
import Combine

@MainActor
class MealRepository: ObservableObject {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - CRUD Operations
    
    func getAllMeals() -> [Meal] {
        let descriptor = FetchDescriptor<Meal>(
            sortBy: [SortDescriptor(\.datetime, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func getMealsForMonth(year: Int, month: Int) -> [Meal] {
        let calendar = Calendar.current
        let startDate = calendar.date(from: DateComponents(year: year, month: month, day: 1))!
        let endDate = calendar.date(byAdding: .month, value: 1, to: startDate)!
        
        var descriptor = FetchDescriptor<Meal>(
            predicate: #Predicate<Meal> { meal in
                meal.datetime >= startDate && meal.datetime < endDate
            },
            sortBy: [SortDescriptor(\.datetime, order: .reverse)]
        )
        
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func insert(_ meal: Meal) {
        modelContext.insert(meal)
        try? modelContext.save()
    }
    
    func update(_ meal: Meal) {
        try? modelContext.save()
    }
    
    func delete(_ meal: Meal) {
        modelContext.delete(meal)
        try? modelContext.save()
    }
    
    // MARK: - Search Operations
    
    func searchByName(_ query: String) -> [Meal] {
        guard !query.isEmpty else { return [] }
        
        // SwiftData Predicate doesn't support localizedCaseInsensitiveContains,
        // so we fetch all meals and filter in memory
        let allMeals = getAllMeals()
        return allMeals.filter { meal in
            meal.itemName.localizedCaseInsensitiveContains(query)
        }
    }
    
    func searchByPlace(_ query: String) -> [Meal] {
        guard !query.isEmpty else { return [] }
        
        // SwiftData Predicate doesn't support localizedCaseInsensitiveContains,
        // so we fetch all meals and filter in memory
        let allMeals = getAllMeals()
        return allMeals.filter { meal in
            meal.location?.localizedCaseInsensitiveContains(query) ?? false
        }
    }
    
    // MARK: - Query Helpers
    
    func getMealsForDate(_ date: Date) -> [Meal] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        var descriptor = FetchDescriptor<Meal>(
            predicate: #Predicate<Meal> { meal in
                meal.datetime >= startOfDay && meal.datetime < endOfDay
            },
            sortBy: [SortDescriptor(\.datetime, order: .reverse)]
        )
        
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func getMealsForDateRange(start: Date, end: Date) -> [Meal] {
        var descriptor = FetchDescriptor<Meal>(
            predicate: #Predicate<Meal> { meal in
                meal.datetime >= start && meal.datetime <= end
            },
            sortBy: [SortDescriptor(\.datetime, order: .reverse)]
        )
        
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func getUniqueItemNames() -> [String] {
        let meals = getAllMeals()
        return Array(Set(meals.map { $0.itemName })).sorted()
    }
    
    func getUniqueLocations() -> [String] {
        let meals = getAllMeals()
        return Array(Set(meals.compactMap { $0.location })).sorted()
    }
    
    // MARK: - Statistics
    
    func getTotalSpent(for meals: [Meal]) -> Double {
        meals.reduce(0) { $0 + $1.cost }
    }
    
    func getAveragePerMeal(for meals: [Meal]) -> Double {
        guard !meals.isEmpty else { return 0 }
        return getTotalSpent(for: meals) / Double(meals.count)
    }
}


