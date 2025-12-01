//
//  SearchViewModel.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import Combine

@MainActor
class SearchViewModel: ObservableObject {
    @Published var searchQuery: String = ""
    @Published var searchType: SearchType = .mealName
    @Published var sortOption: MealViewModel.SortOption = .dateDescending
    
    private let repository: MealRepository
    
    enum SearchType: String, CaseIterable {
        case mealName = "Meal Name"
        case place = "Place/Location"
    }
    
    init(repository: MealRepository) {
        self.repository = repository
    }
    
    var searchResults: [Meal] {
        guard !searchQuery.isEmpty else { return [] }
        
        let results: [Meal]
        switch searchType {
        case .mealName:
            results = repository.searchByName(searchQuery)
        case .place:
            results = repository.searchByPlace(searchQuery)
        }
        
        return applySort(to: results)
    }
    
    private func applySort(to meals: [Meal]) -> [Meal] {
        var sorted = meals
        switch sortOption {
        case .amountAscending:
            sorted.sort { $0.cost < $1.cost }
        case .amountDescending:
            sorted.sort { $0.cost > $1.cost }
        case .dateAscending:
            sorted.sort { $0.datetime < $1.datetime }
        case .dateDescending:
            sorted.sort { $0.datetime > $1.datetime }
        }
        return sorted
    }
    
    var totalResults: Int {
        searchResults.count
    }
    
    var totalAmount: Double {
        repository.getTotalSpent(for: searchResults)
    }
    
    var averageAmount: Double {
        repository.getAveragePerMeal(for: searchResults)
    }
}


