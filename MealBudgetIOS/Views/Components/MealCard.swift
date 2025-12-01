//
//  MealCard.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct MealCard: View {
    let meal: Meal
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }
    
    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(meal.itemName)
                        .font(.headline)
                    
                    if let location = meal.location, !location.isEmpty {
                        Text(location)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(dateFormatter.string(from: meal.datetime))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(currencyFormatter.string(from: NSNumber(value: meal.cost)) ?? "$0.00")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    if let category = meal.category, let mealCategory = MealCategory(rawValue: category) {
                        Text(mealCategory.displayName)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.2))
                            .foregroundColor(.blue)
                            .cornerRadius(8)
                    }
                }
            }
            
            if let notes = meal.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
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
        .contentShape(Rectangle())
        .onTapGesture {
            onEdit()
        }
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

#Preview {
    MealCard(
        meal: Meal(itemName: "Pizza", location: "Domino's", datetime: Date(), cost: 15.99, category: "Dinner", notes: "Large pepperoni"),
        onEdit: {},
        onDelete: {}
    )
    .padding()
}


