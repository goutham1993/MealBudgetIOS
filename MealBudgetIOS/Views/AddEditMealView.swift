//
//  AddEditMealView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData

struct AddEditMealView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel: AddEditMealViewModel
    @State private var showingItemNameSuggestions = false
    @State private var showingLocationSuggestions = false
    
    init(modelContext: ModelContext, meal: Meal? = nil) {
        let repository = MealRepository(modelContext: modelContext)
        _viewModel = StateObject(wrappedValue: AddEditMealViewModel(repository: repository, meal: meal))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("🍽️ Meal Details") {
                    VStack(alignment: .leading) {
                        Text("Item Name *")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("Enter meal name", text: $viewModel.itemName)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: viewModel.itemName) { oldValue, newValue in
                                showingItemNameSuggestions = !newValue.isEmpty
                            }
                        
                        if showingItemNameSuggestions && !viewModel.filteredItemNameSuggestions(for: viewModel.itemName).isEmpty {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(viewModel.filteredItemNameSuggestions(for: viewModel.itemName), id: \.self) { suggestion in
                                        Button(action: {
                                            viewModel.itemName = suggestion
                                            showingItemNameSuggestions = false
                                        }) {
                                            HStack {
                                                Image(systemName: "clock")
                                                    .foregroundColor(.secondary)
                                                Text(suggestion)
                                                Spacer()
                                            }
                                            .padding(.vertical, 4)
                                        }
                                    }
                                }
                            }
                            .frame(maxHeight: 150)
                        }
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Location/Place")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("Enter location", text: $viewModel.location)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: viewModel.location) { oldValue, newValue in
                                showingLocationSuggestions = !newValue.isEmpty
                            }
                        
                        if showingLocationSuggestions && !viewModel.filteredLocationSuggestions(for: viewModel.location).isEmpty {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(viewModel.filteredLocationSuggestions(for: viewModel.location), id: \.self) { suggestion in
                                        Button(action: {
                                            viewModel.location = suggestion
                                            showingLocationSuggestions = false
                                        }) {
                                            HStack {
                                                Image(systemName: "clock")
                                                    .foregroundColor(.secondary)
                                                Text(suggestion)
                                                Spacer()
                                            }
                                            .padding(.vertical, 4)
                                        }
                                    }
                                }
                            }
                            .frame(maxHeight: 150)
                        }
                    }
                    
                    DatePicker("Date & Time *", selection: $viewModel.datetime, displayedComponents: [.date, .hourAndMinute])
                    
                    VStack(alignment: .leading) {
                        Text("Cost *")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("0.00", text: $viewModel.cost)
                            .textFieldStyle(.roundedBorder)
                            #if os(iOS)
                            .keyboardType(.decimalPad)
                            #endif
                    }
                    
                    Picker("Category", selection: $viewModel.selectedCategory) {
                        Text("None").tag(nil as MealCategory?)
                        ForEach(MealCategory.allCases, id: \.self) { category in
                            Text(category.displayName).tag(category as MealCategory?)
                        }
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Notes")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextEditor(text: $viewModel.notes)
                            .frame(minHeight: 100)
                    }
                }
            }
            .navigationTitle(viewModel.isEditing ? "✏️ Edit Meal" : "➕ Add Meal")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if viewModel.save() {
                            // Refresh streak tracking after saving a meal
                            NotificationCenter.default.post(name: NSNotification.Name("MealSaved"), object: nil)
                            dismiss()
                        }
                    }
                    .disabled(viewModel.itemName.isEmpty || Double(viewModel.cost) == nil || Double(viewModel.cost) ?? 0 <= 0)
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.save() {
                            // Refresh streak tracking after saving a meal
                            NotificationCenter.default.post(name: NSNotification.Name("MealSaved"), object: nil)
                            dismiss()
                        }
                    }
                    .disabled(viewModel.itemName.isEmpty || Double(viewModel.cost) == nil || Double(viewModel.cost) ?? 0 <= 0)
                }
                #endif
            }
        }
    }
}

