//
//  SettingsView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    NavigationLink(destination: NotificationSettingsView(modelContext: modelContext)) {
                        HStack {
                            Text("🔔")
                            Text("Notifications")
                        }
                    }
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Configure daily reminders and streak notifications")
                }
                
                Section {
                    NavigationLink(destination: ExportImportView(modelContext: modelContext)) {
                        HStack {
                            Text("💾")
                            Text("Export & Import Data")
                        }
                    }
                } header: {
                    Text("Data Management")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

