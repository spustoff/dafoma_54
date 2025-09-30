//
//  SampleDataGenerator.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

extension DataManager {
    func generateSampleData() {
        // Only generate sample data if no data exists
        if trips.isEmpty && expenses.isEmpty && tasks.isEmpty && localSpots.isEmpty && dailyTips.isEmpty {
            generateSampleTrips()
            generateSampleExpenses()
            generateSampleTasks()
            generateSampleLocalSpots()
            generateSampleDailyTips()
        }
    }
    
    private func generateSampleTrips() {
        let sampleTrips = [
            Trip(
                title: "Tokyo Adventure",
                destination: "Tokyo, Japan",
                startDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date(),
                endDate: Calendar.current.date(byAdding: .day, value: 37, to: Date()) ?? Date(),
                budget: 3500,
                currency: "USD",
                description: "Exploring the vibrant culture, amazing food, and modern technology of Tokyo"
            ),
            Trip(
                title: "European Discovery",
                destination: "Paris, France",
                startDate: Calendar.current.date(byAdding: .day, value: 60, to: Date()) ?? Date(),
                endDate: Calendar.current.date(byAdding: .day, value: 74, to: Date()) ?? Date(),
                budget: 4200,
                currency: "EUR",
                description: "A romantic journey through Paris, Rome, and Barcelona"
            )
        ]
        
        for trip in sampleTrips {
            trips.append(trip)
        }
        saveTrips()
    }
    
    private func generateSampleExpenses() {
        let sampleExpenses = [
            Expense(
                title: "Flight to Tokyo",
                amount: 850,
                currency: "USD",
                category: .transportation,
                date: Date(),
                location: "Airport",
                notes: "Round trip flight booking"
            ),
            Expense(
                title: "Hotel Shibuya",
                amount: 120,
                currency: "USD",
                category: .accommodation,
                date: Date(),
                location: "Shibuya, Tokyo",
                notes: "3 nights accommodation"
            ),
            Expense(
                title: "Sushi Dinner",
                amount: 45,
                currency: "USD",
                category: .food,
                date: Date(),
                location: "Ginza, Tokyo",
                notes: "Amazing omakase experience"
            )
        ]
        
        for expense in sampleExpenses {
            expenses.append(expense)
        }
        saveExpenses()
    }
    
    private func generateSampleTasks() {
        let sampleTasks = [
            TravelTask(
                title: "Book Flight Tickets",
                description: "Find and book the best flight deals for Tokyo trip",
                dueDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()),
                priority: .high,
                category: .booking
            ),
            TravelTask(
                title: "Apply for Visa",
                description: "Submit visa application with all required documents",
                dueDate: Calendar.current.date(byAdding: .day, value: 14, to: Date()),
                priority: .urgent,
                category: .documentation
            ),
            TravelTask(
                title: "Pack Winter Clothes",
                description: "Pack appropriate clothing for the season",
                dueDate: Calendar.current.date(byAdding: .day, value: 28, to: Date()),
                priority: .medium,
                category: .packing
            ),
            TravelTask(
                title: "Research Local Customs",
                description: "Learn about Japanese etiquette and cultural norms",
                dueDate: Calendar.current.date(byAdding: .day, value: 21, to: Date()),
                priority: .medium,
                category: .research
            )
        ]
        
        for task in sampleTasks {
            tasks.append(task)
        }
        saveTasks()
    }
    
    private func generateSampleLocalSpots() {
        let sampleSpots = [
            LocalSpot(
                name: "Senso-ji Temple",
                description: "Tokyo's oldest temple, a beautiful example of traditional Japanese architecture with vibrant markets nearby.",
                category: .attraction,
                location: "Asakusa, Tokyo",
                rating: 4.8,
                priceRange: .free
            ),
            LocalSpot(
                name: "Tsukiji Outer Market",
                description: "Famous fish market with incredible fresh sushi and street food. Best visited early morning.",
                category: .restaurant,
                location: "Tsukiji, Tokyo",
                rating: 4.7,
                priceRange: .budget
            ),
            LocalSpot(
                name: "Shibuya Sky",
                description: "Stunning 360-degree observation deck offering panoramic views of Tokyo's skyline.",
                category: .attraction,
                location: "Shibuya, Tokyo",
                rating: 4.6,
                priceRange: .moderate
            ),
            LocalSpot(
                name: "Meiji Shrine",
                description: "Peaceful Shinto shrine surrounded by a beautiful forest in the heart of the city.",
                category: .culture,
                location: "Shibuya, Tokyo",
                rating: 4.5,
                priceRange: .free
            ),
            LocalSpot(
                name: "Robot Restaurant",
                description: "Unique dining experience with robot shows, neon lights, and energetic performances.",
                category: .nightlife,
                location: "Shinjuku, Tokyo",
                rating: 4.2,
                priceRange: .expensive
            )
        ]
        
        for spot in sampleSpots {
            localSpots.append(spot)
        }
        saveLocalSpots()
    }
    
    private func generateSampleDailyTips() {
        let sampleTips = [
            DailyTip(
                title: "Bow When Greeting",
                content: "In Japan, bowing is a traditional form of greeting. A slight bow of 15 degrees is appropriate for casual encounters, while deeper bows show more respect.",
                category: .cultural
            ),
            DailyTip(
                title: "Remove Shoes Indoors",
                content: "Always remove your shoes when entering homes, temples, traditional restaurants, and some hotels. Look for slippers provided at the entrance.",
                category: .etiquette
            ),
            DailyTip(
                title: "IC Card for Transportation",
                content: "Get a Suica or Pasmo IC card for convenient travel on trains, subways, and buses. You can also use it at many shops and vending machines.",
                category: .transportation
            ),
            DailyTip(
                title: "Cash is King",
                content: "Japan is still largely a cash-based society. Many places don't accept credit cards, so always carry cash. ATMs at 7-Eleven accept foreign cards.",
                category: .budget
            ),
            DailyTip(
                title: "Try Convenience Store Food",
                content: "Don't overlook convenience stores (konbini) like 7-Eleven, FamilyMart, and Lawson. They offer surprisingly high-quality, affordable meals.",
                category: .food
            ),
            DailyTip(
                title: "Golden Gai District",
                content: "Visit Shinjuku's Golden Gai for a unique bar experience. This area has over 200 tiny bars, each with its own character and regular customers.",
                category: .hidden
            )
        ]
        
        for tip in sampleTips {
            dailyTips.append(tip)
        }
        saveDailyTips()
    }
}
