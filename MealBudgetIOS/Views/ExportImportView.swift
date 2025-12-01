//
//  ExportImportView.swift
//  MealBudget
//
//  Created on 2025-01-27.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ExportImportView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedFormat: ExportFormat = .json
    @State private var showingExportSuccess = false
    @State private var showingImportSuccess = false
    @State private var showingImportError = false
    @State private var importErrorMessage = ""
    @State private var importedCount = 0
    @State private var showingExportPicker = false
    @State private var showingImportPicker = false
    
    private let repository: MealRepository
    
    enum ExportFormat: String, CaseIterable {
        case json = "JSON"
        case csv = "CSV"
    }
    
    init(modelContext: ModelContext) {
        self.repository = MealRepository(modelContext: modelContext)
    }
    
    var body: some View {
        Form {
            Section("📤 Export Data") {
                Picker("Format", selection: $selectedFormat) {
                    ForEach(ExportFormat.allCases, id: \.self) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                
                Button(action: exportData) {
                    HStack {
                        Text("📤")
                        Text("Export Meals")
                    }
                }
            }
            
            Section("📥 Import Data") {
                Picker("Format", selection: $selectedFormat) {
                    ForEach(ExportFormat.allCases, id: \.self) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                
                Button(action: {
                    showingImportPicker = true
                }) {
                    HStack {
                        Text("📥")
                        Text("Import Meals")
                    }
                }
            }
        }
        .navigationTitle("Export & Import")
        //.navigationBarTitleDisplayMode(.inline)
        .fileExporter(
            isPresented: $showingExportPicker,
            document: MealDocument(format: selectedFormat, meals: repository.getAllMeals()),
            contentType: selectedFormat == .json ? .json : .commaSeparatedText,
            defaultFilename: "meals_backup"
        ) { result in
            if case .success = result {
                showingExportSuccess = true
            }
        }
        .fileImporter(
            isPresented: $showingImportPicker,
            allowedContentTypes: selectedFormat == .json ? [.json] : [.commaSeparatedText],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result: result)
        }
        .alert("Export Successful", isPresented: $showingExportSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your meals have been exported successfully.")
        }
        .alert("Import Successful", isPresented: $showingImportSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Successfully imported \(importedCount) meal(s).")
        }
        .alert("Import Error", isPresented: $showingImportError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(importErrorMessage)
        }
    }
    
    private func exportData() {
        showingExportPicker = true
    }
    
    private func handleImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            importData(from: url)
        case .failure(let error):
            importErrorMessage = "Failed to select file: \(error.localizedDescription)"
            showingImportError = true
        }
    }
    
    private func importData(from url: URL) {
        do {
            let data = try Data(contentsOf: url)
            var meals: [Meal] = []
            
            if selectedFormat == .json {
                meals = try JSONDecoder().decode([Meal].self, from: data)
            } else {
                meals = try parseCSV(data: data)
            }
            
            // Import meals with duplicate detection
            let existingMeals = repository.getAllMeals()
            var imported = 0
            
            for meal in meals {
                // Check for duplicates (same itemName, datetime, and cost)
                let isDuplicate = existingMeals.contains { existing in
                    existing.itemName == meal.itemName &&
                    abs(existing.datetime.timeIntervalSince(meal.datetime)) < 3600 && // Within 1 hour
                    abs(existing.cost - meal.cost) < 0.01 // Same cost
                }
                
                if !isDuplicate {
                    repository.insert(meal)
                    imported += 1
                }
            }
            
            importedCount = imported
            showingImportSuccess = true
        } catch {
            importErrorMessage = "Failed to import data: \(error.localizedDescription)"
            showingImportError = true
        }
    }
    
    private func parseCSV(data: Data) throws -> [Meal] {
        guard let string = String(data: data, encoding: .utf8) else {
            throw NSError(domain: "CSVParseError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid CSV encoding"])
        }
        
        let lines = string.components(separatedBy: .newlines)
        guard lines.count > 1 else {
            throw NSError(domain: "CSVParseError", code: 2, userInfo: [NSLocalizedDescriptionKey: "CSV file is empty"])
        }
        
        let headers = lines[0].components(separatedBy: ",")
        var meals: [Meal] = []
        
        for line in lines.dropFirst() {
            guard !line.trimmingCharacters(in: .whitespaces).isEmpty else { continue }
            
            let values = parseCSVLine(line)
            guard values.count == headers.count else { continue }
            
            var itemName: String?
            var location: String?
            var datetime: Date?
            var cost: Double?
            var category: String?
            var notes: String?
            
            for (index, header) in headers.enumerated() {
                let value = values[index].trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                
                switch header.lowercased() {
                case "itemname", "item_name":
                    itemName = value
                case "location":
                    location = value.isEmpty ? nil : value
                case "datetime", "date_time":
                    let formatter = ISO8601DateFormatter()
                    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                    datetime = formatter.date(from: value) ?? Date()
                case "cost":
                    cost = Double(value)
                case "category":
                    category = value.isEmpty ? nil : value
                case "notes":
                    notes = value.isEmpty ? nil : value
                default:
                    break
                }
            }
            
            if let itemName = itemName, let datetime = datetime, let cost = cost {
                let meal = Meal(
                    itemName: itemName,
                    location: location,
                    datetime: datetime,
                    cost: cost,
                    category: category,
                    notes: notes
                )
                meals.append(meal)
            }
        }
        
        return meals
    }
    
    private func parseCSVLine(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false
        
        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == "," && !inQuotes {
                result.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }
        result.append(current)
        return result
    }
}

// MARK: - FileDocument for Export
struct MealDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json, .commaSeparatedText] }
    
    let format: ExportImportView.ExportFormat
    let meals: [Meal]
    
    init(format: ExportImportView.ExportFormat, meals: [Meal]) {
        self.format = format
        self.meals = meals
    }
    
    init(configuration: ReadConfiguration) throws {
        // Not used for export
        format = .json
        meals = []
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data: Data
        
        if format == .json {
            data = try JSONEncoder().encode(meals)
        } else {
            data = generateCSV(from: meals)
        }
        
        return FileWrapper(regularFileWithContents: data)
    }
    
    private func generateCSV(from meals: [Meal]) -> Data {
        var csv = "id,itemName,location,datetime,cost,category,notes\n"
        
        for meal in meals {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            let dateString = formatter.string(from: meal.datetime)
            
            let id = String(meal.persistentModelID.hashValue)
            let itemName = "\"\(meal.itemName.replacingOccurrences(of: "\"", with: "\"\""))\""
            let location = meal.location.map { "\"\($0.replacingOccurrences(of: "\"", with: "\"\""))\"" } ?? ""
            let cost = String(meal.cost)
            let category = meal.category.map { "\"\($0)\"" } ?? ""
            let notes = meal.notes.map { "\"\($0.replacingOccurrences(of: "\"", with: "\"\""))\"" } ?? ""
            
            csv += "\(id),\(itemName),\(location),\(dateString),\(cost),\(category),\(notes)\n"
        }
        
        return csv.data(using: .utf8) ?? Data()
    }
}

