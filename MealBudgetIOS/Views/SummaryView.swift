//
//  SummaryView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData

struct SummaryView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: SummaryViewModel
    
    init(modelContext: ModelContext, year: Int, month: Int) {
        let repository = MealRepository(modelContext: modelContext)
        _viewModel = StateObject(wrappedValue: SummaryViewModel(repository: repository, year: year, month: month))
    }
    
    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    overallStatisticsView
                    weekdayWeekendView
                    categorySummaryView
                    placeSummaryView
                    notesSummaryView
                    outlierMealsView
                }
                .padding(.vertical)
            }
            .navigationTitle("Summary")
        }
    }
    
    @ViewBuilder
    private var overallStatisticsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📊 Overall Statistics")
                .font(.headline)
                .padding(.horizontal)
            
            HStack(spacing: 12) {
                SummaryCard(
                    title: "💰 Total Spent",
                    value: currencyFormatter.string(from: NSNumber(value: viewModel.totalSpent)) ?? "$0.00",
                    color: .green
                )
                SummaryCard(
                    title: "🍽️ Total Meals",
                    value: "\(viewModel.totalMeals)"
                )
                SummaryCard(
                    title: "📈 Average/Meal",
                    value: currencyFormatter.string(from: NSNumber(value: viewModel.averagePerMeal)) ?? "$0.00"
                )
            }
            .padding(.horizontal)
        }
    }
    
    @ViewBuilder
    private var weekdayWeekendView: some View {
        let weekdayWeekend = viewModel.weekdayWeekendSummary
        VStack(alignment: .leading, spacing: 12) {
            Text("📅 Weekday vs Weekend")
                .font(.headline)
                .padding(.horizontal)
            
            HStack(spacing: 12) {
                weekdayCard(weekdayWeekend: weekdayWeekend)
                weekendCard(weekdayWeekend: weekdayWeekend)
            }
            .padding(.horizontal)
        }
    }
    
    @ViewBuilder
    private func weekdayCard(weekdayWeekend: SummaryViewModel.WeekdayWeekendSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("💼 Weekday")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("\(weekdayWeekend.weekdayCount) meals")
                .font(.title3)
                .fontWeight(.semibold)
            Text(currencyFormatter.string(from: NSNumber(value: weekdayWeekend.weekdayTotal)) ?? "$0.00")
                .font(.headline)
            Text("Avg: \(currencyFormatter.string(from: NSNumber(value: weekdayWeekend.weekdayAverage)) ?? "$0.00")")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        #if canImport(UIKit)
        .background(Color(uiColor: .systemBackground))
        #else
        .background(Color(NSColor.controlBackgroundColor))
        #endif
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    @ViewBuilder
    private func weekendCard(weekdayWeekend: SummaryViewModel.WeekdayWeekendSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("🎉 Weekend")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("\(weekdayWeekend.weekendCount) meals")
                .font(.title3)
                .fontWeight(.semibold)
            Text(currencyFormatter.string(from: NSNumber(value: weekdayWeekend.weekendTotal)) ?? "$0.00")
                .font(.headline)
            Text("Avg: \(currencyFormatter.string(from: NSNumber(value: weekdayWeekend.weekendAverage)) ?? "$0.00")")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        #if canImport(UIKit)
        .background(Color(uiColor: .systemBackground))
        #else
        .background(Color(NSColor.controlBackgroundColor))
        #endif
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    @ViewBuilder
    private var categorySummaryView: some View {
        let categories = viewModel.categorySummaries
        if !categories.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("📂 Category Summary")
                    .font(.headline)
                    .padding(.horizontal)
                
                ForEach(categories, id: \.category) { category in
                    categoryCard(category: category)
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private func categoryCard(category: SummaryViewModel.CategorySummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(category.category)
                    .font(.headline)
                Spacer()
                Text(currencyFormatter.string(from: NSNumber(value: category.total)) ?? "$0.00")
                    .font(.headline)
            }
            
            HStack {
                Text("\(category.count) meals")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(String(format: "%.1f%%", category.percentage))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * CGFloat(category.percentage / 100), height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
        }
        .padding()
        #if canImport(UIKit)
        .background(Color(uiColor: .systemBackground))
        #else
        .background(Color(NSColor.controlBackgroundColor))
        #endif
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    @ViewBuilder
    private var placeSummaryView: some View {
        let places = viewModel.placeSummaries
        if !places.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("📍 Top Locations")
                    .font(.headline)
                    .padding(.horizontal)
                
                ForEach(places.prefix(10), id: \.place) { place in
                    placeCard(place: place)
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private func placeCard(place: SummaryViewModel.PlaceSummary) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(place.place)
                    .font(.headline)
                Text("\(place.count) meals")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(currencyFormatter.string(from: NSNumber(value: place.total)) ?? "$0.00")
                .font(.headline)
        }
        .padding()
        #if canImport(UIKit)
        .background(Color(uiColor: .systemBackground))
        #else
        .background(Color(NSColor.controlBackgroundColor))
        #endif
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    @ViewBuilder
    private var notesSummaryView: some View {
        let mealsWithNotes = viewModel.mealsWithNotes
        if !mealsWithNotes.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("📝 Meals with Notes")
                    .font(.headline)
                    .padding(.horizontal)
                
                ForEach(mealsWithNotes.prefix(10)) { meal in
                    mealWithNotesCard(meal: meal)
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private func mealWithNotesCard(meal: Meal) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(meal.itemName)
                    .font(.headline)
                Spacer()
                Text(currencyFormatter.string(from: NSNumber(value: meal.cost)) ?? "$0.00")
                    .font(.subheadline)
            }
            Text(meal.datetime, style: .date)
                .font(.caption)
                .foregroundColor(.secondary)
            if let notes = meal.notes {
                Text(notes)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        #if canImport(UIKit)
        .background(Color(uiColor: .systemBackground))
        #else
        .background(Color(NSColor.controlBackgroundColor))
        #endif
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    @ViewBuilder
    private var outlierMealsView: some View {
        let outliers = viewModel.outlierMeals(threshold: 50.0)
        if !outliers.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("💸 Expensive Meals (>$50)")
                    .font(.headline)
                    .padding(.horizontal)
                
                ForEach(outliers) { meal in
                    outlierMealCard(meal: meal)
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private func outlierMealCard(meal: Meal) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(meal.itemName)
                    .font(.headline)
                Text(meal.datetime, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(currencyFormatter.string(from: NSNumber(value: meal.cost)) ?? "$0.00")
                .font(.headline)
                .foregroundColor(.orange)
        }
        .padding()
        #if canImport(UIKit)
        .background(Color(uiColor: .systemBackground))
        #else
        .background(Color(NSColor.controlBackgroundColor))
        #endif
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}


