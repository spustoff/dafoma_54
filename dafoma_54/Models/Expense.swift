//
//  Expense.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

struct Expense: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var amount: Double
    var currency: String
    var category: ExpenseCategory
    var date: Date
    var location: String
    var notes: String
    var tripId: UUID?
    var receipt: String? // Base64 encoded image or file path
    
    init(title: String, amount: Double, currency: String = "USD", category: ExpenseCategory, date: Date = Date(), location: String = "", notes: String = "") {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.currency = currency
        self.category = category
        self.date = date
        self.location = location
        self.notes = notes
    }
}

enum ExpenseCategory: String, CaseIterable, Codable {
    case accommodation = "Accommodation"
    case transportation = "Transportation"
    case food = "Food & Dining"
    case activities = "Activities"
    case shopping = "Shopping"
    case health = "Health & Medical"
    case communication = "Communication"
    case miscellaneous = "Miscellaneous"
    
    var icon: String {
        switch self {
        case .accommodation: return "bed.double.fill"
        case .transportation: return "car.fill"
        case .food: return "fork.knife"
        case .activities: return "ticket.fill"
        case .shopping: return "bag.fill"
        case .health: return "cross.fill"
        case .communication: return "phone.fill"
        case .miscellaneous: return "ellipsis.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .accommodation: return "#28a809"
        case .transportation: return "#e6053a"
        case .food: return "#d17305"
        case .activities: return "#28a809"
        case .shopping: return "#e6053a"
        case .health: return "#d17305"
        case .communication: return "#28a809"
        case .miscellaneous: return "#e6053a"
        }
    }
}

struct Budget: Identifiable, Codable {
    let id: UUID
    var totalAmount: Double
    var currency: String
    var categoryBudgets: [ExpenseCategory: Double]
    var spentAmount: Double
    var remainingAmount: Double {
        return totalAmount - spentAmount
    }
    
    init(totalAmount: Double, currency: String = "USD") {
        self.id = UUID()
        self.totalAmount = totalAmount
        self.currency = currency
        self.categoryBudgets = [:]
        self.spentAmount = 0
    }
}
