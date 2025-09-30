//
//  MainTabView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appSettings: AppSettings
    @StateObject private var tripViewModel = TripViewModel()
    @StateObject private var expenseViewModel = ExpenseViewModel()
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var discoverViewModel = LocalDiscoverViewModel()
    
    var body: some View {
        TabView {
            // Home/Dashboard
            DashboardView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .environmentObject(tripViewModel)
                .environmentObject(expenseViewModel)
                .environmentObject(taskViewModel)
            
            // Trips
            TripsView()
                .tabItem {
                    Image(systemName: "airplane.departure")
                    Text("Trips")
                }
                .environmentObject(tripViewModel)
            
            // Expenses
            ExpensesView()
                .tabItem {
                    Image(systemName: "dollarsign.circle.fill")
                    Text("Expenses")
                }
                .environmentObject(expenseViewModel)
                .environmentObject(tripViewModel)
            
            // Tasks
            TasksView()
                .tabItem {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Tasks")
                }
                .environmentObject(taskViewModel)
                .environmentObject(tripViewModel)
            
            // Discover
            DiscoverView()
                .tabItem {
                    Image(systemName: "location.magnifyingglass")
                    Text("Discover")
                }
                .environmentObject(discoverViewModel)
        }
        .accentColor(.appPrimary)
        .background(Color.appBackground)
    }
}

#Preview {
    MainTabView()
        .environmentObject(AppSettings.shared)
        .environmentObject(DataManager.shared)
}
