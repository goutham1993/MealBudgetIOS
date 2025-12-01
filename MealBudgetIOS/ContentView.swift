//
//  ContentView.swift
//  MealBudget
//
//  Created by goutham pajjuru on 11/10/25.
//

import SwiftUI
import SwiftData
import Combine

class SharedState: ObservableObject {
    @Published var selectedYear: Int
    @Published var selectedMonth: Int
    
    init() {
        let calendar = Calendar.current
        let now = Date()
        self.selectedYear = calendar.component(.year, from: now)
        self.selectedMonth = calendar.component(.month, from: now)
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var sharedState = SharedState()

    var body: some View {
        TabView {
            MealsView(modelContext: modelContext, sharedState: sharedState)
                .tabItem {
                    Label("Meals", systemImage: "fork.knife")
                }
            
            SummaryView(modelContext: modelContext, year: sharedState.selectedYear, month: sharedState.selectedMonth)
                .tabItem {
                    Label("Summary", systemImage: "chart.bar")
                    }
            
            ChartsView(modelContext: modelContext, year: sharedState.selectedYear, month: sharedState.selectedMonth)
                .tabItem {
                    Label("Charts", systemImage: "chart.line.uptrend.xyaxis")
        }
            
            CalendarView(modelContext: modelContext)
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Meal.self, inMemory: true)
}
