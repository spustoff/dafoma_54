//
//  ExpensesView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct ExpensesView: View {
    @EnvironmentObject var expenseViewModel: ExpenseViewModel
    @EnvironmentObject var tripViewModel: TripViewModel
    @State private var isShowingAddExpense = false
    @State private var selectedSegment = 0
    
    private let segments = ["All", "Categories", "Trips"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerSection
                    
                    // Segment Control
                    segmentControl
                    
                    // Content
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            switch selectedSegment {
                            case 0: allExpensesContent
                            case 1: categoriesContent
                            case 2: tripsContent
                            default: allExpensesContent
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $isShowingAddExpense) {
            AddExpenseView()
                .environmentObject(expenseViewModel)
                .environmentObject(tripViewModel)
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Expenses")
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
                
                Text("Total: \(formatCurrency(expenseViewModel.totalExpenses))")
                    .font(.appSubheadline)
                    .foregroundColor(.appPrimary)
            }
            
            Spacer()
            
            Button(action: { isShowingAddExpense = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.appPrimary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    private var segmentControl: some View {
        Picker("View Mode", selection: $selectedSegment) {
            ForEach(0..<segments.count, id: \.self) { index in
                Text(segments[index]).tag(index)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var allExpensesContent: some View {
        ForEach(expenseViewModel.filteredExpenses, id: \.id) { expense in
            ExpenseRow(expense: expense)
        }
    }
    
    private var categoriesContent: some View {
        ForEach(ExpenseCategory.allCases, id: \.self) { category in
            let categoryExpenses = expenseViewModel.expensesByCategory[category] ?? []
            if !categoryExpenses.isEmpty {
                CategorySection(
                    category: category,
                    expenses: categoryExpenses,
                    total: expenseViewModel.categoryTotals[category] ?? 0
                )
            }
        }
    }
    
    private var tripsContent: some View {
        ForEach(tripViewModel.trips, id: \.id) { trip in
            let tripExpenses = expenseViewModel.getExpensesForTrip(trip)
            if !tripExpenses.isEmpty {
                TripExpenseSection(
                    trip: trip,
                    expenses: tripExpenses,
                    total: expenseViewModel.getTotalForTrip(trip)
                )
            }
        }
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}

struct ExpenseRow: View {
    let expense: Expense
    
    var body: some View {
        HStack(spacing: 16) {
            // Category Icon
            Image(systemName: expense.category.icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(hex: expense.category.color))
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(Color(hex: expense.category.color).opacity(0.1))
                )
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title)
                    .font(.appSubheadline)
                    .foregroundColor(.textPrimary)
                
                HStack {
                    Text(expense.category.rawValue)
                        .font(.appCaption)
                        .foregroundColor(.textSecondary)
                    
                    if !expense.location.isEmpty {
                        Text("•")
                            .foregroundColor(.textTertiary)
                        
                        Text(expense.location)
                            .font(.appCaption)
                            .foregroundColor(.textSecondary)
                    }
                }
                
                Text(formatDate(expense.date))
                    .font(.appCaption2)
                    .foregroundColor(.textTertiary)
            }
            
            Spacer()
            
            // Amount
            VStack(alignment: .trailing, spacing: 2) {
                Text(formatCurrency(expense.amount, currency: expense.currency))
                    .font(.appSubheadline)
                    .foregroundColor(.textPrimary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .cardStyle()
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func formatCurrency(_ amount: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: amount)) ?? "\(currency) 0"
    }
}

struct CategorySection: View {
    let category: ExpenseCategory
    let expenses: [Expense]
    let total: Double
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Image(systemName: category.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(hex: category.color))
                
                Text(category.rawValue)
                    .font(.appHeadline)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text(formatCurrency(total))
                    .font(.appSubheadline)
                    .foregroundColor(Color(hex: category.color))
            }
            
            // Expenses
            ForEach(expenses.prefix(3), id: \.id) { expense in
                ExpenseRow(expense: expense)
            }
            
            if expenses.count > 3 {
                Text("+ \(expenses.count - 3) more")
                    .font(.appCaption)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(16)
        .cardStyle()
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}

struct TripExpenseSection: View {
    let trip: Trip
    let expenses: [Expense]
    let total: Double
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(trip.title)
                        .font(.appHeadline)
                        .foregroundColor(.textPrimary)
                    
                    Text(trip.destination)
                        .font(.appCaption)
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatCurrency(total))
                        .font(.appSubheadline)
                        .foregroundColor(.appPrimary)
                    
                    if trip.budget > 0 {
                        Text("\(Int((total / trip.budget) * 100))% of budget")
                            .font(.appCaption2)
                            .foregroundColor(total > trip.budget ? .error : .textSecondary)
                    }
                }
            }
            
            // Recent Expenses
            ForEach(expenses.prefix(3), id: \.id) { expense in
                ExpenseRow(expense: expense)
            }
            
            if expenses.count > 3 {
                Text("+ \(expenses.count - 3) more expenses")
                    .font(.appCaption)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(16)
        .cardStyle()
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}

#Preview {
    ExpensesView()
        .environmentObject(ExpenseViewModel())
        .environmentObject(TripViewModel())
}
