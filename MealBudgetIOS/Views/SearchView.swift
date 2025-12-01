//
//  SearchView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData
#if canImport(UIKit)
import UIKit
#endif

struct SearchView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: SearchViewModel
    @State private var selectedMealForEdit: Meal?
    @State private var mealToDelete: Meal?
    @State private var showingDeleteConfirmation = false
    
    init(modelContext: ModelContext) {
        let repository = MealRepository(modelContext: modelContext)
        _viewModel = StateObject(wrappedValue: SearchViewModel(repository: repository))
    }
    
    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                VStack(spacing: 12) {
                    Picker("Search Type", selection: $viewModel.searchType) {
                        ForEach(SearchViewModel.SearchType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search...", text: $viewModel.searchQuery)
                            .textFieldStyle(.plain)
                    }
                    .padding()
                    #if canImport(UIKit)
                    .background(Color(uiColor: .systemGray6))
                    #else
                    .background(Color(NSColor.controlBackgroundColor))
                    #endif
                    .cornerRadius(10)
                    
                    // Summary Card
                    if !viewModel.searchQuery.isEmpty && !viewModel.searchResults.isEmpty {
                        HStack(spacing: 12) {
                            SummaryCard(
                                title: "📊 Results",
                                value: "\(viewModel.totalResults)",
                                subtitle: nil
                            )
                            SummaryCard(
                                title: "💰 Total Amount",
                                value: currencyFormatter.string(from: NSNumber(value: viewModel.totalAmount)) ?? "$0.00",
                                subtitle: nil,
                                color: .green
                            )
                            SummaryCard(
                                title: "📈 Average",
                                value: currencyFormatter.string(from: NSNumber(value: viewModel.averageAmount)) ?? "$0.00",
                                subtitle: nil
                            )
                        }
                    }
                    
                    // Sort Options
                    if !viewModel.searchResults.isEmpty {
                        Menu {
                            ForEach(MealViewModel.SortOption.allCases, id: \.self) { option in
                                Button(option.rawValue) {
                                    viewModel.sortOption = option
                                }
                            }
                        } label: {
                            HStack {
                                Image(systemName: "arrow.up.arrow.down")
                                Text("Sort")
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            #if canImport(UIKit)
                    .background(Color(uiColor: .systemGray6))
                    #else
                    .background(Color(NSColor.controlBackgroundColor))
                    #endif
                            .cornerRadius(8)
                        }
                    }
                }
                .padding()
                #if canImport(UIKit)
                .background(Color(uiColor: .systemGroupedBackground))
                #else
                .background(Color(NSColor.controlBackgroundColor))
                #endif
                
                // Results
                if viewModel.searchQuery.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Text("🔍")
                            .font(.system(size: 60))
                        Text("Search for meals")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Text("Enter a search query to find meals")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else if viewModel.searchResults.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Text("🔎")
                            .font(.system(size: 60))
                        Text("No results found")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Text("Try a different search term")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.searchResults) { meal in
                                MealCard(
                                    meal: meal,
                                    onEdit: {
                                        selectedMealForEdit = meal
                                    },
                                    onDelete: {
                                        mealToDelete = meal
                                        showingDeleteConfirmation = true
                                    }
                                )
                                .padding(.horizontal)
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Search")
            .sheet(item: $selectedMealForEdit) { meal in
                AddEditMealView(modelContext: modelContext, meal: meal)
                    .onDisappear {
                        selectedMealForEdit = nil
                    }
            }
            .alert("Delete Meal", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    if let meal = mealToDelete {
                        let repo = MealRepository(modelContext: modelContext)
                        repo.delete(meal)
                        mealToDelete = nil
                    }
                }
            } message: {
                if let meal = mealToDelete {
                    Text("Are you sure you want to delete '\(meal.itemName)'?")
                }
            }
        }
    }
}

