//
//  DashboardView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appSettings: AppSettings
    @EnvironmentObject var tripViewModel: TripViewModel
    @EnvironmentObject var expenseViewModel: ExpenseViewModel
    @EnvironmentObject var taskViewModel: TaskViewModel
    @State private var isShowingSettings = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        // Header
                        headerSection
                        
                        // Quick Stats
                        quickStatsSection
                        
                        // Current Trips
                        if !tripViewModel.currentTrips.isEmpty {
                            currentTripsSection
                        }
                        
                        // Upcoming Trips
                        if !tripViewModel.upcomingTrips.isEmpty {
                            upcomingTripsSection
                        }
                        
                        // Recent Tasks
                        recentTasksSection
                        
                        // Recent Expenses
                        recentExpensesSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView()
                .environmentObject(appSettings)
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingText)
                    .font(.appTitle3)
                    .foregroundColor(.textSecondary)
                
                Text(appSettings.userName.isEmpty ? "Traveler" : appSettings.userName)
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
            }
            
            Spacer()
            
            Button(action: { isShowingSettings = true }) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.appPrimary)
            }
        }
        .padding(.top, 20)
    }
    
    private var quickStatsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Quick Overview")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                StatCard(
                    title: "Active Trips",
                    value: "\(tripViewModel.currentTrips.count + tripViewModel.upcomingTrips.count)",
                    icon: "airplane.departure",
                    color: .appPrimary
                )
                
                StatCard(
                    title: "Pending Tasks",
                    value: "\(taskViewModel.pendingTasks.count)",
                    icon: "checkmark.circle",
                    color: .appAccent
                )
                
                StatCard(
                    title: "This Month",
                    value: formatCurrency(monthlyExpenses),
                    icon: "dollarsign.circle",
                    color: .appSecondary
                )
                
                StatCard(
                    title: "Productivity",
                    value: "\(Int(taskViewModel.getProductivityScore() * 100))%",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .appPrimary
                )
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var currentTripsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Current Trips")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            ForEach(tripViewModel.currentTrips.prefix(2), id: \.id) { trip in
                TripCard(trip: trip, viewModel: tripViewModel)
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var upcomingTripsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Upcoming Trips")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
                
                NavigationLink("View All", destination: TripsView())
                    .font(.appSubheadline)
                    .foregroundColor(.appPrimary)
            }
            
            ForEach(tripViewModel.upcomingTrips.prefix(3), id: \.id) { trip in
                TripCard(trip: trip, viewModel: tripViewModel)
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var recentTasksSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Tasks")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
                
                NavigationLink("View All", destination: TasksView())
                    .font(.appSubheadline)
                    .foregroundColor(.appPrimary)
            }
            
            ForEach(taskViewModel.filteredTasks.prefix(4), id: \.id) { task in
                TaskRow(task: task, viewModel: taskViewModel)
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var recentExpensesSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Expenses")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
                
                NavigationLink("View All", destination: ExpensesView())
                    .font(.appSubheadline)
                    .foregroundColor(.appPrimary)
            }
            
            ForEach(expenseViewModel.filteredExpenses.prefix(4), id: \.id) { expense in
                ExpenseRow(expense: expense)
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }
    
    private var monthlyExpenses: Double {
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: Date())
        let currentYear = calendar.component(.year, from: Date())
        
        return expenseViewModel.expenses.filter { expense in
            let expenseMonth = calendar.component(.month, from: expense.date)
            let expenseYear = calendar.component(.year, from: expense.date)
            return expenseMonth == currentMonth && expenseYear == currentYear
        }.reduce(0) { $0 + $1.amount }
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = appSettings.preferredCurrency
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(color)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(value)
                        .font(.appTitle)
                        .foregroundColor(.textPrimary)
                    Spacer()
                }
                
                HStack {
                    Text(title)
                        .font(.appCaption)
                        .foregroundColor(.textSecondary)
                    Spacer()
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.surfaceBackground)
        )
    }
}

#Preview {
    DashboardView()
        .environmentObject(AppSettings.shared)
        .environmentObject(TripViewModel())
        .environmentObject(ExpenseViewModel())
        .environmentObject(TaskViewModel())
}
