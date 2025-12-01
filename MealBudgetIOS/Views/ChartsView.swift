//
//  ChartsView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData
import Charts

struct ChartsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: ChartsViewModel
    @State private var selectedYear: Int
    @State private var selectedMonth: Int
    
    init(modelContext: ModelContext, year: Int, month: Int) {
        let repository = MealRepository(modelContext: modelContext)
        _viewModel = StateObject(wrappedValue: ChartsViewModel(repository: repository, year: year, month: month))
        _selectedYear = State(initialValue: year)
        _selectedMonth = State(initialValue: month)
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
                VStack(spacing: 24) {
                    monthYearSelectorView
                    monthlySpendingTrendView
                    averageCostPerMealView
                    savingsComparisonView
                    categoryDistributionView
                    weekdayWeekendView
                }
                .padding(.vertical)
            }
            .navigationTitle("Charts")
        }
    }
    
    @ViewBuilder
    private var monthYearSelectorView: some View {
        HStack {
            Picker("Year", selection: $selectedYear) {
                ForEach(2020...2030, id: \.self) { year in
                    Text("\(year)").tag(year)
                }
            }
            .pickerStyle(.menu)
            
            Picker("Month", selection: $selectedMonth) {
                ForEach(1...12, id: \.self) { month in
                    Text(monthName(month)).tag(month)
                }
            }
            .pickerStyle(.menu)
        }
        .padding()
        .onChange(of: selectedYear) { _, _ in
            viewModel.selectedYear = selectedYear
            viewModel.selectedMonth = selectedMonth
        }
        .onChange(of: selectedMonth) { _, _ in
            viewModel.selectedYear = selectedYear
            viewModel.selectedMonth = selectedMonth
        }
    }
    
    @ViewBuilder
    private var monthlySpendingTrendView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("📈 Monthly Spending Trend (Last 12 Months)")
                .font(.headline)
                .padding(.horizontal)
            
            let monthlyData = viewModel.monthlySpendingTrend
            if !monthlyData.isEmpty {
                Chart {
                    ForEach(Array(monthlyData.enumerated()), id: \.offset) { index, data in
                        LineMark(
                            x: .value("Month", "\(data.month)\n\(data.year)"),
                            y: .value("Amount", data.total)
                        )
                        .foregroundStyle(.blue)
                        .interpolationMethod(.catmullRom)
                        
                        AreaMark(
                            x: .value("Month", "\(data.month)\n\(data.year)"),
                            y: .value("Amount", data.total)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue.opacity(0.3), .blue.opacity(0.0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .frame(height: 200)
                .padding()
                //.background(Color(uiColor: .systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var averageCostPerMealView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("💵 Average Cost Per Meal (Last 12 Months)")
                .font(.headline)
                .padding(.horizontal)
            
            let averageData = viewModel.averageCostPerMealTrend
            if !averageData.isEmpty {
                Chart {
                    ForEach(Array(averageData.enumerated()), id: \.offset) { index, data in
                        LineMark(
                            x: .value("Month", "\(data.month)\n\(data.year)"),
                            y: .value("Average", data.total)
                        )
                        .foregroundStyle(.green)
                        .interpolationMethod(.catmullRom)
                    }
                }
                .frame(height: 200)
                .padding()
                //.background(Color(uiColor: .systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var savingsComparisonView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("💰 Savings Comparison")
                .font(.headline)
                .padding(.horizontal)
            
            let comparison = viewModel.savingsComparison
            Chart {
                BarMark(
                    x: .value("Month", "Current"),
                    y: .value("Amount", comparison.currentMonth)
                )
                .foregroundStyle(.blue)
                
                BarMark(
                    x: .value("Month", "Previous"),
                    y: .value("Amount", comparison.previousMonth)
                )
                .foregroundStyle(.gray)
            }
            .frame(height: 200)
            .padding()
            #if canImport(UIKit)
            .background(Color(uiColor: .systemBackground))
            #else
            .background(Color(NSColor.controlBackgroundColor))
            #endif
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
            .padding(.horizontal)
            
            HStack {
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Difference: \(currencyFormatter.string(from: NSNumber(value: comparison.difference)) ?? "$0.00")")
                        .font(.headline)
                        .foregroundColor(comparison.difference >= 0 ? .green : .red)
                }
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var categoryDistributionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("📊 Category Distribution")
                .font(.headline)
                .padding(.horizontal)
            
            let categoryData = viewModel.categoryDistribution
            if !categoryData.isEmpty {
                Chart {
                    ForEach(categoryData, id: \.category) { data in
                        SectorMark(
                            angle: .value("Amount", data.amount),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .foregroundStyle(by: .value("Category", data.category))
                        .annotation(position: .overlay) {
                            Text(String(format: "%.0f%%", data.percentage))
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                    }
                }
                .frame(height: 300)
                .padding()
                //.background(Color(uiColor: .systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var weekdayWeekendView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("📅 Weekday vs Weekend")
                .font(.headline)
                .padding(.horizontal)
            
            let weekdayWeekendData = viewModel.weekdayWeekendDistribution
            if !weekdayWeekendData.isEmpty {
                Chart {
                    ForEach(weekdayWeekendData, id: \.type) { data in
                        SectorMark(
                            angle: .value("Amount", data.amount),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .foregroundStyle(by: .value("Type", data.type))
                        .annotation(position: .overlay) {
                            Text(String(format: "%.0f%%", data.percentage))
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                    }
                }
                .frame(height: 300)
                .padding()
                //.background(Color(uiColor: .systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                .padding(.horizontal)
            }
        }
    }
    
    private func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        let date = Calendar.current.date(from: DateComponents(month: month))!
        return formatter.string(from: date)
    }
}


