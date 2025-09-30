//
//  TripViewModel.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import SwiftUI

class TripViewModel: ObservableObject {
    @Published var trips: [Trip] = []
    @Published var selectedTrip: Trip?
    @Published var isShowingAddTrip = false
    @Published var isShowingTripDetail = false
    @Published var searchText = ""
    
    private let dataManager = DataManager.shared
    private let suggestionService = SmartSuggestionService.shared
    
    init() {
        loadTrips()
    }
    
    private func loadTrips() {
        trips = dataManager.trips
    }
    
    var filteredTrips: [Trip] {
        if searchText.isEmpty {
            return trips.sorted { $0.startDate < $1.startDate }
        } else {
            return trips.filter { trip in
                trip.title.localizedCaseInsensitiveContains(searchText) ||
                trip.destination.localizedCaseInsensitiveContains(searchText) ||
                trip.description.localizedCaseInsensitiveContains(searchText)
            }.sorted { $0.startDate < $1.startDate }
        }
    }
    
    var upcomingTrips: [Trip] {
        return trips.filter { $0.startDate > Date() && !$0.isCompleted }
            .sorted { $0.startDate < $1.startDate }
    }
    
    var pastTrips: [Trip] {
        return trips.filter { $0.endDate < Date() || $0.isCompleted }
            .sorted { $0.startDate > $1.startDate }
    }
    
    var currentTrips: [Trip] {
        let now = Date()
        return trips.filter { trip in
            trip.startDate <= now && trip.endDate >= now && !trip.isCompleted
        }
    }
    
    func addTrip(_ trip: Trip) {
        dataManager.addTrip(trip)
        loadTrips()
    }
    
    func updateTrip(_ trip: Trip) {
        dataManager.updateTrip(trip)
        loadTrips()
    }
    
    func deleteTrip(_ trip: Trip) {
        dataManager.deleteTrip(trip)
        loadTrips()
    }
    
    func selectTrip(_ trip: Trip) {
        selectedTrip = trip
        isShowingTripDetail = true
    }
    
    func generateSmartSuggestions(for trip: Trip) -> [ItineraryItem] {
        return suggestionService.generateItinerarySuggestions(for: trip)
    }
    
    func generateTaskSuggestions(for trip: Trip) -> [TravelTask] {
        return suggestionService.generateTaskSuggestions(for: trip)
    }
    
    func getBudgetBreakdown(for trip: Trip) -> [ExpenseCategory: Double] {
        return suggestionService.generateBudgetBreakdown(for: trip)
    }
    
    func getTripProgress(_ trip: Trip) -> Double {
        let totalItems = trip.itinerary.count
        if totalItems == 0 { return 0.0 }
        
        let completedItems = trip.itinerary.filter { $0.isCompleted }.count
        return Double(completedItems) / Double(totalItems)
    }
    
    func getTripExpenseTotal(_ trip: Trip) -> Double {
        return dataManager.expenses
            .filter { $0.tripId == trip.id }
            .reduce(0) { $0 + $1.amount }
    }
    
    func getRemainingBudget(_ trip: Trip) -> Double {
        let spent = getTripExpenseTotal(trip)
        return trip.budget - spent
    }
    
    func getDaysUntilTrip(_ trip: Trip) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: trip.startDate)
        return max(0, components.day ?? 0)
    }
    
    func getTripDuration(_ trip: Trip) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: trip.startDate, to: trip.endDate)
        return max(1, (components.day ?? 0) + 1)
    }
}
