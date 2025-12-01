//
//  AddEditMealViewModel.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AddEditMealViewModel: ObservableObject {
    @Published var itemName: String = ""
    @Published var location: String = ""
    @Published var datetime: Date = Date()
    @Published var cost: String = ""
    @Published var selectedCategory: MealCategory?
    @Published var notes: String = ""
    
    @Published var itemNameSuggestions: [String] = []
    @Published var locationSuggestions: [String] = []
    
    private let repository: MealRepository
    private var editingMeal: Meal?
    
    var isEditing: Bool {
        editingMeal != nil
    }
    
    init(repository: MealRepository, meal: Meal? = nil) {
        self.repository = repository
        self.editingMeal = meal
        
        if let meal = meal {
            loadMeal(meal)
        } else {
            // Auto-select category based on current time
            selectedCategory = MealCategory.categoryForTime()
        }
        
        loadSuggestions()
    }
    
    private func loadMeal(_ meal: Meal) {
        itemName = meal.itemName
        location = meal.location ?? ""
        datetime = meal.datetime
        cost = String(format: "%.2f", meal.cost)
        selectedCategory = MealCategory(rawValue: meal.category ?? "")
        notes = meal.notes ?? ""
    }
    
    func loadSuggestions() {
        itemNameSuggestions = repository.getUniqueItemNames()
        locationSuggestions = repository.getUniqueLocations()
    }
    
    func filteredItemNameSuggestions(for query: String) -> [String] {
        guard !query.isEmpty else { return itemNameSuggestions }
        return itemNameSuggestions.filter { $0.localizedCaseInsensitiveContains(query) }
    }
    
    func filteredLocationSuggestions(for query: String) -> [String] {
        guard !query.isEmpty else { return locationSuggestions }
        return locationSuggestions.filter { $0.localizedCaseInsensitiveContains(query) }
    }
    
    func save() -> Bool {
        guard validate() else { return false }
        
        let costValue = Double(cost) ?? 0.0
        
        if let meal = editingMeal {
            meal.itemName = itemName
            meal.location = location.isEmpty ? nil : location
            meal.datetime = datetime
            meal.cost = costValue
            meal.category = selectedCategory?.rawValue
            meal.notes = notes.isEmpty ? nil : notes
            repository.update(meal)
        } else {
            let newMeal = Meal(
                itemName: itemName,
                location: location.isEmpty ? nil : location,
                datetime: datetime,
                cost: costValue,
                category: selectedCategory?.rawValue,
                notes: notes.isEmpty ? nil : notes
            )
            repository.insert(newMeal)
        }
        
        return true
    }
    
    private func validate() -> Bool {
        guard !itemName.trimmingCharacters(in: .whitespaces).isEmpty else {
            return false
        }
        
        guard let costValue = Double(cost), costValue > 0 else {
            return false
        }
        
        return true
    }
}


