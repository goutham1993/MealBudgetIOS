//
//  CalendarView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var showingMealsForDate = false
    @State private var mealsForSelectedDate: [Meal] = []
    
    private let repository: MealRepository
    
    init(modelContext: ModelContext) {
        self.repository = MealRepository(modelContext: modelContext)
    }
    
    private var calendar: Calendar {
        Calendar.current
    }
    
    private var monthYearFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
    
    private var selectedDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Month Navigation
                HStack {
                    Button(action: previousMonth) {
                        Image(systemName: "chevron.left")
                    }
                    
                    Spacer()
                    
                    Text(monthYearFormatter.string(from: currentMonth))
                        .font(.headline)
                    
                    Spacer()
                    
                    Button(action: nextMonth) {
                        Image(systemName: "chevron.right")
                    }
                }
                .padding()
                
                // Calendar Grid
                let days = daysInMonth()
                let firstWeekday = firstWeekdayOfMonth()
                
                VStack(spacing: 0) {
                    // Weekday Headers
                    HStack(spacing: 0) {
                        ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                            Text(day)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                    
                    // Calendar Days
                    calendarDaysView(days: days, firstWeekday: firstWeekday)
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Calendar")
            .sheet(isPresented: $showingMealsForDate) {
                NavigationView {
                    List {
                        ForEach(mealsForSelectedDate) { meal in
                            MealCard(
                                meal: meal,
                                onEdit: {},
                                onDelete: {}
                            )
                            .listRowInsets(EdgeInsets())
                        }
                    }
                    .navigationTitle(selectedDateFormatter.string(from: selectedDate))
                    #if os(iOS)
                    .navigationBarTitleDisplayMode(.inline)
                    #endif
                    .toolbar {
                        #if os(iOS)
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") {
                                showingMealsForDate = false
                            }
                        }
                        #else
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") {
                                showingMealsForDate = false
                            }
                        }
                        #endif
                    }
                }
            }
        }
    }
    
    private func daysInMonth() -> [Date] {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        let startOfMonth = calendar.date(from: components)!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        
        return range.compactMap { day in
            calendar.date(byAdding: .day, value: day - 1, to: startOfMonth)
        }
    }
    
    private func firstWeekdayOfMonth() -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        let firstDay = calendar.date(from: components)!
        return calendar.component(.weekday, from: firstDay) - 1
    }
    
    private func hasMealsOnDate(_ date: Date) -> Bool {
        let meals = repository.getMealsForDate(date)
        return !meals.isEmpty
    }
    
    private func loadMealsForDate(_ date: Date) {
        mealsForSelectedDate = repository.getMealsForDate(date)
    }
    
    private func previousMonth() {
        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth)!
    }
    
    private func nextMonth() {
        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth)!
    }
    
    @ViewBuilder
    private func calendarDaysView(days: [Date], firstWeekday: Int) -> some View {
        ForEach(0..<6) { week in
            HStack(spacing: 0) {
                ForEach(0..<7) { day in
                    calendarDayView(week: week, day: day, days: days, firstWeekday: firstWeekday)
                }
            }
        }
    }
    
    @ViewBuilder
    private func calendarDayView(week: Int, day: Int, days: [Date], firstWeekday: Int) -> some View {
        let dayNumber = week * 7 + day - firstWeekday + 1
        
        if dayNumber > 0 && dayNumber <= days.count {
            let date = days[dayNumber - 1]
            let hasMeals = hasMealsOnDate(date)
            let isToday = calendar.isDateInToday(date)
            let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
            
            Button(action: {
                selectedDate = date
                loadMealsForDate(date)
                showingMealsForDate = true
            }) {
                VStack(spacing: 4) {
                    Text("\(calendar.component(.day, from: date))")
                        .font(.system(size: 16, weight: isToday ? .bold : .regular))
                        .foregroundColor(isToday ? .white : (isSelected ? .blue : .primary))
                    
                    if hasMeals {
                        Circle()
                            .fill(isToday ? .white : .blue)
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isToday ? Color.blue : (isSelected ? Color.blue.opacity(0.1) : Color.clear))
                )
            }
        } else {
            Spacer()
                .frame(maxWidth: .infinity, minHeight: 50)
        }
    }
}


