//
//  Meal.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import Foundation
import SwiftData

@Model
final class Meal {
    var itemName: String
    var location: String?
    var datetime: Date
    var cost: Double
    var category: String?
    var notes: String?
    
    init(itemName: String, location: String? = nil, datetime: Date = Date(), cost: Double, category: String? = nil, notes: String? = nil) {
        self.itemName = itemName
        self.location = location
        self.datetime = datetime
        self.cost = cost
        self.category = category
        self.notes = notes
    }
}

// MARK: - Meal Category
enum MealCategory: String, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
    
    var emoji: String {
        switch self {
        case .breakfast: return "🌅"
        case .lunch: return "🍽️"
        case .dinner: return "🌙"
        case .snack: return "🍿"
        }
    }
    
    var displayName: String {
        "\(emoji) \(rawValue)"
    }
    
    static func categoryForTime(_ date: Date = Date()) -> MealCategory {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 7..<10:
            return .breakfast
        case 10..<16:
            return .lunch
        case 16..<19:
            return .snack
        case 19...23, 0..<7:
            return .dinner
        default:
            return .lunch
        }
    }
}

// MARK: - Codable Support for Export/Import
extension Meal: Codable {
    enum CodingKeys: String, CodingKey {
        case id
        case itemName
        case location
        case datetime
        case cost
        case category
        case notes
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let itemName = try container.decode(String.self, forKey: .itemName)
        let location = try container.decodeIfPresent(String.self, forKey: .location)
        let datetimeString = try container.decode(String.self, forKey: .datetime)
        let cost = try container.decode(Double.self, forKey: .cost)
        let category = try container.decodeIfPresent(String.self, forKey: .category)
        let notes = try container.decodeIfPresent(String.self, forKey: .notes)
        
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let datetime = formatter.date(from: datetimeString) ?? Date()
        
        self.init(itemName: itemName, location: location, datetime: datetime, cost: cost, category: category, notes: notes)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(persistentModelID.hashValue, forKey: .id)
        try container.encode(itemName, forKey: .itemName)
        try container.encodeIfPresent(location, forKey: .location)
        
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        try container.encode(formatter.string(from: datetime), forKey: .datetime)
        
        try container.encode(cost, forKey: .cost)
        try container.encodeIfPresent(category, forKey: .category)
        try container.encodeIfPresent(notes, forKey: .notes)
    }
}


