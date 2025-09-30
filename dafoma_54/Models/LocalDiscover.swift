//
//  LocalDiscover.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

struct LocalSpot: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String
    var category: SpotCategory
    var location: String
    var coordinates: Coordinates?
    var rating: Double
    var priceRange: PriceRange
    var openingHours: String
    var website: String?
    var phoneNumber: String?
    var images: [String] // URLs or local image names
    var tags: [String]
    var isBookmarked: Bool
    var visitedDate: Date?
    var userNotes: String
    
    init(name: String, description: String, category: SpotCategory, location: String, rating: Double = 0.0, priceRange: PriceRange = .free) {
        self.id = UUID()
        self.name = name
        self.description = description
        self.category = category
        self.location = location
        self.rating = rating
        self.priceRange = priceRange
        self.openingHours = ""
        self.images = []
        self.tags = []
        self.isBookmarked = false
        self.userNotes = ""
    }
}

struct Coordinates: Codable {
    let latitude: Double
    let longitude: Double
}

enum SpotCategory: String, CaseIterable, Codable {
    case restaurant = "Restaurant"
    case cafe = "Cafe"
    case attraction = "Attraction"
    case museum = "Museum"
    case park = "Park"
    case shopping = "Shopping"
    case nightlife = "Nightlife"
    case culture = "Culture"
    case nature = "Nature"
    case adventure = "Adventure"
    case relaxation = "Relaxation"
    case local = "Local Experience"
    
    var icon: String {
        switch self {
        case .restaurant: return "fork.knife"
        case .cafe: return "cup.and.saucer.fill"
        case .attraction: return "star.fill"
        case .museum: return "building.columns.fill"
        case .park: return "tree.fill"
        case .shopping: return "bag.fill"
        case .nightlife: return "moon.stars.fill"
        case .culture: return "theatermasks.fill"
        case .nature: return "leaf.fill"
        case .adventure: return "mountain.2.fill"
        case .relaxation: return "spa"
        case .local: return "person.2.fill"
        }
    }
    
    var color: String {
        switch self {
        case .restaurant, .cafe: return "#d17305"
        case .attraction, .museum, .culture: return "#28a809"
        case .park, .nature: return "#28a809"
        case .shopping, .nightlife: return "#e6053a"
        case .adventure, .relaxation, .local: return "#d17305"
        }
    }
}

enum PriceRange: String, CaseIterable, Codable {
    case free = "Free"
    case budget = "$"
    case moderate = "$$"
    case expensive = "$$$"
    case luxury = "$$$$"
    
    var description: String {
        switch self {
        case .free: return "Free"
        case .budget: return "Budget-friendly"
        case .moderate: return "Moderate"
        case .expensive: return "Expensive"
        case .luxury: return "Luxury"
        }
    }
}

struct DailyTip: Identifiable, Codable {
    let id: UUID
    var title: String
    var content: String
    var category: TipCategory
    var date: Date
    var isRead: Bool
    var isFavorite: Bool
    
    init(title: String, content: String, category: TipCategory) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.category = category
        self.date = Date()
        self.isRead = false
        self.isFavorite = false
    }
}

enum TipCategory: String, CaseIterable, Codable {
    case cultural = "Cultural"
    case safety = "Safety"
    case budget = "Budget"
    case food = "Food"
    case transportation = "Transportation"
    case language = "Language"
    case etiquette = "Etiquette"
    case hidden = "Hidden Gems"
    
    var icon: String {
        switch self {
        case .cultural: return "theatermasks.fill"
        case .safety: return "shield.fill"
        case .budget: return "dollarsign.circle.fill"
        case .food: return "fork.knife"
        case .transportation: return "car.fill"
        case .language: return "textformat.abc"
        case .etiquette: return "hand.raised.fill"
        case .hidden: return "eye.fill"
        }
    }
}
