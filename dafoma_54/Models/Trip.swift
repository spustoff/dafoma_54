//
//  Trip.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

struct Trip: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var budget: Double
    var currency: String
    var description: String
    var itinerary: [ItineraryItem]
    var expenses: [Expense]
    var tasks: [TravelTask]
    var isCompleted: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(title: String, destination: String, startDate: Date, endDate: Date, budget: Double = 0, currency: String = "USD", description: String = "") {
        self.id = UUID()
        self.title = title
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.budget = budget
        self.currency = currency
        self.description = description
        self.itinerary = []
        self.expenses = []
        self.tasks = []
        self.isCompleted = false
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

struct ItineraryItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var description: String
    var location: String
    var date: Date
    var startTime: Date?
    var endTime: Date?
    var category: ItineraryCategory
    var isCompleted: Bool
    var notes: String
    
    init(title: String, description: String = "", location: String, date: Date, category: ItineraryCategory = .activity) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.location = location
        self.date = date
        self.category = category
        self.isCompleted = false
        self.notes = ""
    }
}

enum ItineraryCategory: String, CaseIterable, Codable {
    case accommodation = "Accommodation"
    case transportation = "Transportation"
    case activity = "Activity"
    case dining = "Dining"
    case shopping = "Shopping"
    case sightseeing = "Sightseeing"
    case meeting = "Meeting"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .accommodation: return "bed.double.fill"
        case .transportation: return "car.fill"
        case .activity: return "figure.walk"
        case .dining: return "fork.knife"
        case .shopping: return "bag.fill"
        case .sightseeing: return "camera.fill"
        case .meeting: return "person.2.fill"
        case .other: return "star.fill"
        }
    }
}
