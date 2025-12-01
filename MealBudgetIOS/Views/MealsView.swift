//
//  MealsView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData
#if canImport(UIKit)
import UIKit
#endif

struct MealsView: View {
    @Environment(\.modelContext) private var modelContext
    @ObservedObject var sharedState: SharedState
    @StateObject private var viewModel: MealViewModel
    @State private var showingAddMeal = false
    @State private var selectedMealForEdit: Meal?
    @State private var mealToDelete: Meal?
    @State private var showingDeleteConfirmation = false
    
    init(modelContext: ModelContext, sharedState: SharedState) {
        self.sharedState = sharedState
        let repository = MealRepository(modelContext: modelContext)
        _viewModel = StateObject(wrappedValue: MealViewModel(repository: repository))
    }
    
    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter
    }
    
    var body: some View {
        NavigationView {
            mainContentView
                .navigationTitle("Meals")
                .toolbar {
                    toolbarContent
                }
                .sheet(isPresented: $showingAddMeal) {
                    AddEditMealView(modelContext: modelContext)
                        .onDisappear {
                            viewModel.loadMeals()
                        }
                }
                .sheet(item: $selectedMealForEdit) { meal in
                    AddEditMealView(modelContext: modelContext, meal: meal)
                        .onDisappear {
                            selectedMealForEdit = nil
                            viewModel.loadMeals()
                        }
                }
                .alert("Delete Meal", isPresented: $showingDeleteConfirmation) {
                    deleteMealAlert
                } message: {
                    if let meal = mealToDelete {
                        Text("Are you sure you want to delete '\(meal.itemName)'?")
                    }
                }
        }
    }
    
    @ViewBuilder
    private var mainContentView: some View {
        VStack(spacing: 0) {
            monthYearSelectorView
            mealListView
        }
    }
    
    @ViewBuilder
    private var monthYearSelectorView: some View {
        VStack(spacing: 12) {
            monthYearPickerView
            summaryCardsView
        }
        .padding(.vertical)
        #if canImport(UIKit)
        .background(Color(uiColor: .systemGroupedBackground))
        #else
        .background(Color(NSColor.controlBackgroundColor))
        #endif
    }
    
    @ViewBuilder
    private var monthYearPickerView: some View {
        HStack {
            Picker("Year", selection: $viewModel.selectedYear) {
                ForEach(2020...2030, id: \.self) { year in
                    Text("\(year)").tag(year)
                }
            }
            .pickerStyle(.menu)
            
            Picker("Month", selection: $viewModel.selectedMonth) {
                ForEach(1...12, id: \.self) { month in
                    Text(monthName(month)).tag(month)
                }
            }
            .pickerStyle(.menu)
            
            Spacer()
            
            sortMenuView
        }
        .padding(.horizontal)
        .onChange(of: viewModel.selectedYear) { oldValue, newValue in
            viewModel.loadMeals()
            sharedState.selectedYear = newValue
        }
        .onChange(of: viewModel.selectedMonth) { oldValue, newValue in
            viewModel.loadMeals()
            sharedState.selectedMonth = newValue
        }
        .onAppear {
            viewModel.selectedYear = sharedState.selectedYear
            viewModel.selectedMonth = sharedState.selectedMonth
            viewModel.loadMeals()
        }
    }
    
    @ViewBuilder
    private var sortMenuView: some View {
        Menu {
            ForEach(MealViewModel.SortOption.allCases, id: \.self) { option in
                Button(option.rawValue) {
                    viewModel.sortOption = option
                    viewModel.applySort()
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
    }
    
    @ViewBuilder
    private var mealListView: some View {
        if viewModel.meals.isEmpty {
            emptyStateView
        } else {
            mealsScrollView
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        Spacer()
        VStack(spacing: 16) {
            Text("🍽️")
                .font(.system(size: 60))
            Text("No meals this month")
                .font(.title2)
                .foregroundColor(.secondary)
            Text("Tap the + button to add your first meal")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        Spacer()
    }
    
    @ViewBuilder
    private var mealsScrollView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.meals) { meal in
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
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        #if os(iOS)
        ToolbarItem(placement: .navigationBarLeading) {
            NavigationLink(destination: SearchView(modelContext: modelContext)) {
                Image(systemName: "magnifyingglass")
            }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            NavigationLink(destination: SettingsView()) {
                Image(systemName: "gearshape")
            }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Button(action: { showingAddMeal = true }) {
                Image(systemName: "plus")
            }
        }
        #else
        ToolbarItem(placement: .automatic) {
            NavigationLink(destination: SearchView(modelContext: modelContext)) {
                Image(systemName: "magnifyingglass")
            }
        }
        ToolbarItem(placement: .automatic) {
            NavigationLink(destination: SettingsView()) {
                Image(systemName: "gearshape")
            }
        }
        ToolbarItem(placement: .automatic) {
            Button(action: { showingAddMeal = true }) {
                Image(systemName: "plus")
            }
        }
        #endif
    }
    
    
    @ViewBuilder
    private var deleteMealAlert: some View {
        Button("Cancel", role: .cancel) { }
        Button("Delete", role: .destructive) {
            if let meal = mealToDelete {
                viewModel.deleteMeal(meal)
                mealToDelete = nil
            }
        }
    }
    
    private func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        let date = Calendar.current.date(from: DateComponents(month: month))!
        return formatter.string(from: date)
    }
    
    @ViewBuilder
    private var summaryCardsView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                SummaryCard(
                    title: "🍽️ Total Meals",
                    value: "\(viewModel.totalMeals)",
                    subtitle: "This month"
                )
                
                SummaryCard(
                    title: "💰 Total Spent",
                    value: currencyFormatter.string(from: NSNumber(value: viewModel.totalAmount)) ?? "$0.00",
                    subtitle: "Average: \(currencyFormatter.string(from: NSNumber(value: viewModel.averagePerMeal)) ?? "$0.00")",
                    color: .green
                )
                
                let savings = viewModel.savingsComparison
                SummaryCard(
                    title: savings >= 0 ? "💵 Savings" : "⚠️ Overspent",
                    value: currencyFormatter.string(from: NSNumber(value: abs(savings))) ?? "$0.00",
                    subtitle: savings >= 0 ? "vs last month" : "vs last month",
                    color: savings >= 0 ? .green : .red
                )
                
                if viewModel.daysLeftInMonth > 0 {
                    SummaryCard(
                        title: "📅 Days Left",
                        value: "\(viewModel.daysLeftInMonth)",
                        subtitle: "In month"
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}

