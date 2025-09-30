//
//  ExpenseViewModel.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import SwiftUI

class ExpenseViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var selectedExpense: Expense?
    @Published var isShowingAddExpense = false
    @Published var isShowingExpenseDetail = false
    @Published var selectedCategory: ExpenseCategory?
    @Published var selectedTrip: Trip?
    @Published var searchText = ""
    
    private let dataManager = DataManager.shared
    
    init() {
        loadExpenses()
    }
    
    private func loadExpenses() {
        expenses = dataManager.expenses
    }
    
    var filteredExpenses: [Expense] {
        var filtered = expenses
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { expense in
                expense.title.localizedCaseInsensitiveContains(searchText) ||
                expense.location.localizedCaseInsensitiveContains(searchText) ||
                expense.notes.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by trip
        if let trip = selectedTrip {
            filtered = filtered.filter { $0.tripId == trip.id }
        }
        
        return filtered.sorted { $0.date > $1.date }
    }
    
    var totalExpenses: Double {
        return filteredExpenses.reduce(0) { $0 + $1.amount }
    }
    
    var expensesByCategory: [ExpenseCategory: [Expense]] {
        return Dictionary(grouping: filteredExpenses) { $0.category }
    }
    
    var categoryTotals: [ExpenseCategory: Double] {
        var totals: [ExpenseCategory: Double] = [:]
        for category in ExpenseCategory.allCases {
            totals[category] = expenses.filter { $0.category == category }
                .reduce(0) { $0 + $1.amount }
        }
        return totals
    }
    
    var monthlyExpenses: [String: Double] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        
        var monthly: [String: Double] = [:]
        for expense in expenses {
            let monthKey = formatter.string(from: expense.date)
            monthly[monthKey, default: 0] += expense.amount
        }
        return monthly
    }
    
    func addExpense(_ expense: Expense) {
        dataManager.addExpense(expense)
        loadExpenses()
    }
    
    func updateExpense(_ expense: Expense) {
        dataManager.updateExpense(expense)
        loadExpenses()
    }
    
    func deleteExpense(_ expense: Expense) {
        dataManager.deleteExpense(expense)
        loadExpenses()
    }
    
    func selectExpense(_ expense: Expense) {
        selectedExpense = expense
        isShowingExpenseDetail = true
    }
    
    func getExpensesForTrip(_ trip: Trip) -> [Expense] {
        return expenses.filter { $0.tripId == trip.id }
    }
    
    func getTotalForTrip(_ trip: Trip) -> Double {
        return getExpensesForTrip(trip).reduce(0) { $0 + $1.amount }
    }
    
    func getCategoryTotalForTrip(_ trip: Trip, category: ExpenseCategory) -> Double {
        return getExpensesForTrip(trip)
            .filter { $0.category == category }
            .reduce(0) { $0 + $1.amount }
    }
    
    func getAverageExpensePerDay(_ trip: Trip) -> Double {
        let tripExpenses = getExpensesForTrip(trip)
        if tripExpenses.isEmpty { return 0 }
        
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: trip.startDate, to: trip.endDate).day ?? 1
        let totalAmount = tripExpenses.reduce(0) { $0 + $1.amount }
        
        return totalAmount / Double(max(1, days))
    }
    
    func getBudgetProgress(_ trip: Trip) -> Double {
        if trip.budget <= 0 { return 0 }
        let spent = getTotalForTrip(trip)
        return min(1.0, spent / trip.budget)
    }
    
    func isOverBudget(_ trip: Trip) -> Bool {
        return getTotalForTrip(trip) > trip.budget
    }
    
    func getRemainingBudget(_ trip: Trip) -> Double {
        return trip.budget - getTotalForTrip(trip)
    }
    
    func clearFilters() {
        selectedCategory = nil
        selectedTrip = nil
        searchText = ""
    }
    
    // Currency conversion (simplified - in real app would use live rates)
    func convertCurrency(amount: Double, from: String, to: String) -> Double {
        // Simplified conversion rates - in production, use a real currency API
        let rates: [String: Double] = [
            "USD": 1.0,
            "EUR": 0.85,
            "GBP": 0.73,
            "JPY": 110.0,
            "CAD": 1.25,
            "AUD": 1.35
        ]
        
        guard let fromRate = rates[from], let toRate = rates[to] else {
            return amount
        }
        
        return (amount / fromRate) * toRate
    }
}
