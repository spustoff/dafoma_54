//
//  TravelTask.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

struct TravelTask: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var description: String
    var dueDate: Date?
    var priority: TaskPriority
    var category: TaskCategory
    var isCompleted: Bool
    var tripId: UUID?
    var createdAt: Date
    var completedAt: Date?
    var reminders: [TaskReminder]
    
    init(title: String, description: String = "", dueDate: Date? = nil, priority: TaskPriority = .medium, category: TaskCategory = .general) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.dueDate = dueDate
        self.priority = priority
        self.category = category
        self.isCompleted = false
        self.createdAt = Date()
        self.reminders = []
    }
}

enum TaskPriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var color: String {
        switch self {
        case .low: return "#28a809"
        case .medium: return "#d17305"
        case .high: return "#e6053a"
        case .urgent: return "#e6053a"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "arrow.down.circle.fill"
        case .medium: return "minus.circle.fill"
        case .high: return "arrow.up.circle.fill"
        case .urgent: return "exclamationmark.circle.fill"
        }
    }
}

enum TaskCategory: String, CaseIterable, Codable {
    case general = "General"
    case booking = "Booking"
    case documentation = "Documentation"
    case packing = "Packing"
    case research = "Research"
    case health = "Health & Safety"
    case finance = "Finance"
    case communication = "Communication"
    
    var icon: String {
        switch self {
        case .general: return "list.bullet"
        case .booking: return "calendar.badge.plus"
        case .documentation: return "doc.text.fill"
        case .packing: return "suitcase.fill"
        case .research: return "magnifyingglass"
        case .health: return "cross.fill"
        case .finance: return "dollarsign.circle.fill"
        case .communication: return "phone.fill"
        }
    }
}

struct TaskReminder: Identifiable, Codable, Hashable {
    let id: UUID
    var date: Date
    var message: String
    var isEnabled: Bool
    
    init(date: Date, message: String, isEnabled: Bool = true) {
        self.id = UUID()
        self.date = date
        self.message = message
        self.isEnabled = isEnabled
    }
}
