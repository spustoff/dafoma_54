//
//  SmartSuggestionService.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

class SmartSuggestionService: ObservableObject {
    static let shared = SmartSuggestionService()
    
    private init() {}
    
    // MARK: - Trip Planning Suggestions
    
    func generateItinerarySuggestions(for trip: Trip, userPreferences: [String] = []) -> [ItineraryItem] {
        let destination = trip.destination.lowercased()
        let tripDuration = Calendar.current.dateComponents([.day], from: trip.startDate, to: trip.endDate).day ?? 1
        
        var suggestions: [ItineraryItem] = []
        
        // Generate suggestions based on destination
        if destination.contains("tokyo") || destination.contains("japan") {
            suggestions.append(contentsOf: generateTokyoSuggestions(for: trip))
        } else if destination.contains("paris") || destination.contains("france") {
            suggestions.append(contentsOf: generateParisSuggestions(for: trip))
        } else if destination.contains("new york") || destination.contains("nyc") {
            suggestions.append(contentsOf: generateNewYorkSuggestions(for: trip))
        } else {
            suggestions.append(contentsOf: generateGenericSuggestions(for: trip))
        }
        
        // Adjust suggestions based on trip duration
        let maxSuggestions = min(tripDuration * 3, 15) // 3 activities per day, max 15
        return Array(suggestions.prefix(maxSuggestions))
    }
    
    private func generateTokyoSuggestions(for trip: Trip) -> [ItineraryItem] {
        let baseDate = trip.startDate
        return [
            ItineraryItem(
                title: "Visit Senso-ji Temple",
                description: "Explore Tokyo's oldest temple and traditional Nakamise shopping street",
                location: "Asakusa, Tokyo",
                date: baseDate,
                category: .sightseeing
            ),
            ItineraryItem(
                title: "Tsukiji Outer Market Food Tour",
                description: "Experience fresh sushi and street food at the famous market",
                location: "Tsukiji, Tokyo",
                date: Calendar.current.date(byAdding: .day, value: 1, to: baseDate) ?? baseDate,
                category: .dining
            ),
            ItineraryItem(
                title: "Shibuya Crossing & Sky Observatory",
                description: "Experience the world's busiest intersection and panoramic city views",
                location: "Shibuya, Tokyo",
                date: Calendar.current.date(byAdding: .day, value: 2, to: baseDate) ?? baseDate,
                category: .sightseeing
            ),
            ItineraryItem(
                title: "Meiji Shrine Visit",
                description: "Find peace in this beautiful Shinto shrine surrounded by forest",
                location: "Shibuya, Tokyo",
                date: Calendar.current.date(byAdding: .day, value: 2, to: baseDate) ?? baseDate,
                category: .sightseeing
            ),
            ItineraryItem(
                title: "TeamLab Borderless",
                description: "Immersive digital art experience in Odaiba",
                location: "Odaiba, Tokyo",
                date: Calendar.current.date(byAdding: .day, value: 3, to: baseDate) ?? baseDate,
                category: .activity
            )
        ]
    }
    
    private func generateParisSuggestions(for trip: Trip) -> [ItineraryItem] {
        let baseDate = trip.startDate
        return [
            ItineraryItem(
                title: "Eiffel Tower Visit",
                description: "Iconic iron tower with stunning city views",
                location: "Champ de Mars, Paris",
                date: baseDate,
                category: .sightseeing
            ),
            ItineraryItem(
                title: "Louvre Museum",
                description: "World's largest art museum, home to the Mona Lisa",
                location: "1st Arrondissement, Paris",
                date: Calendar.current.date(byAdding: .day, value: 1, to: baseDate) ?? baseDate,
                category: .sightseeing
            ),
            ItineraryItem(
                title: "Seine River Cruise",
                description: "Romantic boat ride along the Seine with city landmarks",
                location: "Seine River, Paris",
                date: Calendar.current.date(byAdding: .day, value: 2, to: baseDate) ?? baseDate,
                category: .activity
            ),
            ItineraryItem(
                title: "Montmartre & Sacré-Cœur",
                description: "Artistic district with stunning basilica and street performers",
                location: "Montmartre, Paris",
                date: Calendar.current.date(byAdding: .day, value: 3, to: baseDate) ?? baseDate,
                category: .sightseeing
            )
        ]
    }
    
    private func generateNewYorkSuggestions(for trip: Trip) -> [ItineraryItem] {
        let baseDate = trip.startDate
        return [
            ItineraryItem(
                title: "Central Park Stroll",
                description: "Explore the green heart of Manhattan",
                location: "Central Park, NYC",
                date: baseDate,
                category: .activity
            ),
            ItineraryItem(
                title: "Statue of Liberty & Ellis Island",
                description: "Iconic symbols of freedom and immigration history",
                location: "Liberty Island, NYC",
                date: Calendar.current.date(byAdding: .day, value: 1, to: baseDate) ?? baseDate,
                category: .sightseeing
            ),
            ItineraryItem(
                title: "Broadway Show",
                description: "Experience world-class theater in the Theater District",
                location: "Times Square, NYC",
                date: Calendar.current.date(byAdding: .day, value: 2, to: baseDate) ?? baseDate,
                category: .activity
            )
        ]
    }
    
    private func generateGenericSuggestions(for trip: Trip) -> [ItineraryItem] {
        let baseDate = trip.startDate
        return [
            ItineraryItem(
                title: "City Walking Tour",
                description: "Explore the main attractions and get oriented",
                location: trip.destination,
                date: baseDate,
                category: .sightseeing
            ),
            ItineraryItem(
                title: "Local Market Visit",
                description: "Experience local culture and try regional specialties",
                location: trip.destination,
                date: Calendar.current.date(byAdding: .day, value: 1, to: baseDate) ?? baseDate,
                category: .dining
            ),
            ItineraryItem(
                title: "Museum or Cultural Site",
                description: "Learn about local history and culture",
                location: trip.destination,
                date: Calendar.current.date(byAdding: .day, value: 2, to: baseDate) ?? baseDate,
                category: .sightseeing
            )
        ]
    }
    
    // MARK: - Task Suggestions
    
    func generateTaskSuggestions(for trip: Trip) -> [TravelTask] {
        let daysUntilTrip = Calendar.current.dateComponents([.day], from: Date(), to: trip.startDate).day ?? 0
        var suggestions: [TravelTask] = []
        
        // Essential tasks based on time until trip
        if daysUntilTrip > 60 {
            suggestions.append(TravelTask(
                title: "Research Destination",
                description: "Learn about \(trip.destination) culture, customs, and attractions",
                dueDate: Calendar.current.date(byAdding: .day, value: -45, to: trip.startDate),
                priority: .medium,
                category: .research
            ))
        }
        
        if daysUntilTrip > 30 {
            suggestions.append(TravelTask(
                title: "Book Accommodation",
                description: "Find and book hotels or lodging for your stay",
                dueDate: Calendar.current.date(byAdding: .day, value: -21, to: trip.startDate),
                priority: .high,
                category: .booking
            ))
            
            suggestions.append(TravelTask(
                title: "Check Passport Validity",
                description: "Ensure passport is valid for at least 6 months",
                dueDate: Calendar.current.date(byAdding: .day, value: -30, to: trip.startDate),
                priority: .urgent,
                category: .documentation
            ))
        }
        
        if daysUntilTrip > 14 {
            suggestions.append(TravelTask(
                title: "Get Travel Insurance",
                description: "Purchase comprehensive travel insurance coverage",
                dueDate: Calendar.current.date(byAdding: .day, value: -10, to: trip.startDate),
                priority: .high,
                category: .finance
            ))
        }
        
        if daysUntilTrip > 7 {
            suggestions.append(TravelTask(
                title: "Notify Bank of Travel",
                description: "Inform your bank about international travel plans",
                dueDate: Calendar.current.date(byAdding: .day, value: -5, to: trip.startDate),
                priority: .medium,
                category: .finance
            ))
            
            suggestions.append(TravelTask(
                title: "Pack Essentials",
                description: "Pack clothes and essentials for your trip",
                dueDate: Calendar.current.date(byAdding: .day, value: -2, to: trip.startDate),
                priority: .medium,
                category: .packing
            ))
        }
        
        return suggestions
    }
    
    // MARK: - Budget Suggestions
    
    func generateBudgetBreakdown(for trip: Trip) -> [ExpenseCategory: Double] {
        let totalBudget = trip.budget
        let destination = trip.destination.lowercased()
        
        // Different budget allocations based on destination type
        var breakdown: [ExpenseCategory: Double] = [:]
        
        if destination.contains("tokyo") || destination.contains("japan") {
            // Japan-specific budget allocation
            breakdown[.accommodation] = totalBudget * 0.35
            breakdown[.food] = totalBudget * 0.25
            breakdown[.transportation] = totalBudget * 0.15
            breakdown[.activities] = totalBudget * 0.15
            breakdown[.shopping] = totalBudget * 0.07
            breakdown[.miscellaneous] = totalBudget * 0.03
        } else if destination.contains("europe") || destination.contains("paris") {
            // Europe-specific budget allocation
            breakdown[.accommodation] = totalBudget * 0.40
            breakdown[.food] = totalBudget * 0.20
            breakdown[.transportation] = totalBudget * 0.15
            breakdown[.activities] = totalBudget * 0.15
            breakdown[.shopping] = totalBudget * 0.07
            breakdown[.miscellaneous] = totalBudget * 0.03
        } else {
            // Generic budget allocation
            breakdown[.accommodation] = totalBudget * 0.35
            breakdown[.food] = totalBudget * 0.25
            breakdown[.transportation] = totalBudget * 0.20
            breakdown[.activities] = totalBudget * 0.12
            breakdown[.shopping] = totalBudget * 0.05
            breakdown[.miscellaneous] = totalBudget * 0.03
        }
        
        return breakdown
    }
}
