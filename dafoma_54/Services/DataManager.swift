//
//  DataManager.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var trips: [Trip] = []
    @Published var expenses: [Expense] = []
    @Published var tasks: [TravelTask] = []
    @Published var localSpots: [LocalSpot] = []
    @Published var dailyTips: [DailyTip] = []
    
    private let userDefaults = UserDefaults.standard
    private let tripsKey = "SavedTrips"
    private let expensesKey = "SavedExpenses"
    private let tasksKey = "SavedTasks"
    private let localSpotsKey = "SavedLocalSpots"
    private let dailyTipsKey = "SavedDailyTips"
    
    private init() {
        loadData()
        generateSampleData()
    }
    
    // MARK: - Data Persistence
    
    private func loadData() {
        loadTrips()
        loadExpenses()
        loadTasks()
        loadLocalSpots()
        loadDailyTips()
    }
    
    private func loadTrips() {
        if let data = userDefaults.data(forKey: tripsKey),
           let decodedTrips = try? JSONDecoder().decode([Trip].self, from: data) {
            trips = decodedTrips
        }
    }
    
    private func loadExpenses() {
        if let data = userDefaults.data(forKey: expensesKey),
           let decodedExpenses = try? JSONDecoder().decode([Expense].self, from: data) {
            expenses = decodedExpenses
        }
    }
    
    private func loadTasks() {
        if let data = userDefaults.data(forKey: tasksKey),
           let decodedTasks = try? JSONDecoder().decode([TravelTask].self, from: data) {
            tasks = decodedTasks
        }
    }
    
    private func loadLocalSpots() {
        if let data = userDefaults.data(forKey: localSpotsKey),
           let decodedSpots = try? JSONDecoder().decode([LocalSpot].self, from: data) {
            localSpots = decodedSpots
        }
    }
    
    private func loadDailyTips() {
        if let data = userDefaults.data(forKey: dailyTipsKey),
           let decodedTips = try? JSONDecoder().decode([DailyTip].self, from: data) {
            dailyTips = decodedTips
        }
    }
    
    func saveTrips() {
        if let encoded = try? JSONEncoder().encode(trips) {
            userDefaults.set(encoded, forKey: tripsKey)
        }
    }
    
    func saveExpenses() {
        if let encoded = try? JSONEncoder().encode(expenses) {
            userDefaults.set(encoded, forKey: expensesKey)
        }
    }
    
    func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            userDefaults.set(encoded, forKey: tasksKey)
        }
    }
    
    func saveLocalSpots() {
        if let encoded = try? JSONEncoder().encode(localSpots) {
            userDefaults.set(encoded, forKey: localSpotsKey)
        }
    }
    
    func saveDailyTips() {
        if let encoded = try? JSONEncoder().encode(dailyTips) {
            userDefaults.set(encoded, forKey: dailyTipsKey)
        }
    }
    
    // MARK: - Trip Management
    
    func addTrip(_ trip: Trip) {
        trips.append(trip)
        saveTrips()
    }
    
    func updateTrip(_ trip: Trip) {
        if let index = trips.firstIndex(where: { $0.id == trip.id }) {
            var updatedTrip = trip
            updatedTrip.updatedAt = Date()
            trips[index] = updatedTrip
            saveTrips()
        }
    }
    
    func deleteTrip(_ trip: Trip) {
        trips.removeAll { $0.id == trip.id }
        // Also remove related expenses and tasks
        expenses.removeAll { $0.tripId == trip.id }
        tasks.removeAll { $0.tripId == trip.id }
        saveTrips()
        saveExpenses()
        saveTasks()
    }
    
    // MARK: - Expense Management
    
    func addExpense(_ expense: Expense) {
        expenses.append(expense)
        saveExpenses()
    }
    
    func updateExpense(_ expense: Expense) {
        if let index = expenses.firstIndex(where: { $0.id == expense.id }) {
            expenses[index] = expense
            saveExpenses()
        }
    }
    
    func deleteExpense(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        saveExpenses()
    }
    
    // MARK: - Task Management
    
    func addTask(_ task: TravelTask) {
        tasks.append(task)
        saveTasks()
    }
    
    func updateTask(_ task: TravelTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            saveTasks()
        }
    }
    
    func deleteTask(_ task: TravelTask) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }
    
    func toggleTaskCompletion(_ task: TravelTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            if tasks[index].isCompleted {
                tasks[index].completedAt = Date()
            } else {
                tasks[index].completedAt = nil
            }
            saveTasks()
        }
    }
    
    // MARK: - Local Spots Management
    
    func addLocalSpot(_ spot: LocalSpot) {
        localSpots.append(spot)
        saveLocalSpots()
    }
    
    func updateLocalSpot(_ spot: LocalSpot) {
        if let index = localSpots.firstIndex(where: { $0.id == spot.id }) {
            localSpots[index] = spot
            saveLocalSpots()
        }
    }
    
    func toggleBookmark(_ spot: LocalSpot) {
        if let index = localSpots.firstIndex(where: { $0.id == spot.id }) {
            localSpots[index].isBookmarked.toggle()
            saveLocalSpots()
        }
    }
    
    // MARK: - Daily Tips Management
    
    func markTipAsRead(_ tip: DailyTip) {
        if let index = dailyTips.firstIndex(where: { $0.id == tip.id }) {
            dailyTips[index].isRead = true
            saveDailyTips()
        }
    }
    
    func toggleTipFavorite(_ tip: DailyTip) {
        if let index = dailyTips.firstIndex(where: { $0.id == tip.id }) {
            dailyTips[index].isFavorite.toggle()
            saveDailyTips()
        }
    }
    
    // MARK: - Data Reset
    
    func resetAllData() {
        trips.removeAll()
        expenses.removeAll()
        tasks.removeAll()
        localSpots.removeAll()
        dailyTips.removeAll()
        
        userDefaults.removeObject(forKey: tripsKey)
        userDefaults.removeObject(forKey: expensesKey)
        userDefaults.removeObject(forKey: tasksKey)
        userDefaults.removeObject(forKey: localSpotsKey)
        userDefaults.removeObject(forKey: dailyTipsKey)
        
        generateSampleData()
    }
}
