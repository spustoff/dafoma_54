//
//  LocalDiscoverViewModel.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import SwiftUI

class LocalDiscoverViewModel: ObservableObject {
    @Published var localSpots: [LocalSpot] = []
    @Published var dailyTips: [DailyTip] = []
    @Published var selectedSpot: LocalSpot?
    @Published var selectedTip: DailyTip?
    @Published var isShowingSpotDetail = false
    @Published var isShowingTipDetail = false
    @Published var selectedCategory: SpotCategory?
    @Published var selectedPriceRange: PriceRange?
    @Published var searchText = ""
    @Published var showBookmarkedOnly = false
    @Published var currentTipIndex = 0
    
    private let dataManager = DataManager.shared
    
    init() {
        loadData()
        setupDailyTipRotation()
    }
    
    private func loadData() {
        localSpots = dataManager.localSpots
        dailyTips = dataManager.dailyTips
    }
    
    private func setupDailyTipRotation() {
        // Rotate tips daily based on current date
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        currentTipIndex = (dayOfYear - 1) % max(1, dailyTips.count)
    }
    
    var filteredSpots: [LocalSpot] {
        var filtered = localSpots
        
        // Filter by bookmarks
        if showBookmarkedOnly {
            filtered = filtered.filter { $0.isBookmarked }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { spot in
                spot.name.localizedCaseInsensitiveContains(searchText) ||
                spot.description.localizedCaseInsensitiveContains(searchText) ||
                spot.location.localizedCaseInsensitiveContains(searchText) ||
                spot.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by price range
        if let priceRange = selectedPriceRange {
            filtered = filtered.filter { $0.priceRange == priceRange }
        }
        
        return filtered.sorted { $0.rating > $1.rating }
    }
    
    var featuredSpots: [LocalSpot] {
        return localSpots.filter { $0.rating >= 4.5 }
            .sorted { $0.rating > $1.rating }
            .prefix(5)
            .map { $0 }
    }
    
    var bookmarkedSpots: [LocalSpot] {
        return localSpots.filter { $0.isBookmarked }
    }
    
    var spotsByCategory: [SpotCategory: [LocalSpot]] {
        return Dictionary(grouping: filteredSpots) { $0.category }
    }
    
    var todayTip: DailyTip? {
        guard !dailyTips.isEmpty else { return nil }
        return dailyTips[currentTipIndex]
    }
    
    var unreadTips: [DailyTip] {
        return dailyTips.filter { !$0.isRead }
    }
    
    var favoriteTips: [DailyTip] {
        return dailyTips.filter { $0.isFavorite }
    }
    
    var tipsByCategory: [TipCategory: [DailyTip]] {
        return Dictionary(grouping: dailyTips) { $0.category }
    }
    
    func toggleBookmark(_ spot: LocalSpot) {
        dataManager.toggleBookmark(spot)
        loadData()
    }
    
    func selectSpot(_ spot: LocalSpot) {
        selectedSpot = spot
        isShowingSpotDetail = true
    }
    
    func updateSpot(_ spot: LocalSpot) {
        dataManager.updateLocalSpot(spot)
        loadData()
    }
    
    func markSpotAsVisited(_ spot: LocalSpot) {
        var updatedSpot = spot
        updatedSpot.visitedDate = Date()
        updateSpot(updatedSpot)
    }
    
    func addUserNote(_ spot: LocalSpot, note: String) {
        var updatedSpot = spot
        updatedSpot.userNotes = note
        updateSpot(updatedSpot)
    }
    
    func markTipAsRead(_ tip: DailyTip) {
        dataManager.markTipAsRead(tip)
        loadData()
    }
    
    func toggleTipFavorite(_ tip: DailyTip) {
        dataManager.toggleTipFavorite(tip)
        loadData()
    }
    
    func selectTip(_ tip: DailyTip) {
        selectedTip = tip
        isShowingTipDetail = true
        markTipAsRead(tip)
    }
    
    func getNextTip() -> DailyTip? {
        guard !dailyTips.isEmpty else { return nil }
        let nextIndex = (currentTipIndex + 1) % dailyTips.count
        return dailyTips[nextIndex]
    }
    
    func getPreviousTip() -> DailyTip? {
        guard !dailyTips.isEmpty else { return nil }
        let prevIndex = currentTipIndex == 0 ? dailyTips.count - 1 : currentTipIndex - 1
        return dailyTips[prevIndex]
    }
    
    func navigateToNextTip() {
        guard !dailyTips.isEmpty else { return }
        currentTipIndex = (currentTipIndex + 1) % dailyTips.count
    }
    
    func navigateToPreviousTip() {
        guard !dailyTips.isEmpty else { return }
        currentTipIndex = currentTipIndex == 0 ? dailyTips.count - 1 : currentTipIndex - 1
    }
    
    func getRandomSpot() -> LocalSpot? {
        let availableSpots = localSpots.filter { !$0.isBookmarked }
        return availableSpots.randomElement()
    }
    
    func getSpotsNearby(_ location: String) -> [LocalSpot] {
        return localSpots.filter { spot in
            spot.location.localizedCaseInsensitiveContains(location)
        }
    }
    
    func getTopRatedSpots(limit: Int = 10) -> [LocalSpot] {
        return localSpots.sorted { $0.rating > $1.rating }
            .prefix(limit)
            .map { $0 }
    }
    
    func clearFilters() {
        selectedCategory = nil
        selectedPriceRange = nil
        searchText = ""
        showBookmarkedOnly = false
    }
    
    func getDiscoveryScore() -> Double {
        let totalSpots = localSpots.count
        if totalSpots == 0 { return 0 }
        
        let visitedSpots = localSpots.filter { $0.visitedDate != nil }.count
        let bookmarkedSpots = localSpots.filter { $0.isBookmarked }.count
        
        let visitedRate = Double(visitedSpots) / Double(totalSpots)
        let bookmarkRate = Double(bookmarkedSpots) / Double(totalSpots)
        
        return (visitedRate * 0.7) + (bookmarkRate * 0.3)
    }
}
