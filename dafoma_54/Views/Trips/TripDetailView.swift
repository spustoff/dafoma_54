//
//  TripDetailView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct TripDetailView: View {
    let trip: Trip
    @State private var selectedTab = 0
    
    private let tabs = ["Overview", "Itinerary", "Expenses", "Tasks"]
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerSection
                
                // Tab Control
                tabControl
                
                // Content
                ScrollView {
                    LazyVStack(spacing: 16) {
                        switch selectedTab {
                        case 0: overviewContent
                        case 1: itineraryContent
                        case 2: expensesContent
                        case 3: tasksContent
                        default: overviewContent
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: { }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.appPrimary)
                }
                
                Spacer()
                
                Button(action: { }) {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 20))
                        .foregroundColor(.textSecondary)
                }
            }
            
            VStack(spacing: 8) {
                Text(trip.title)
                    .font(.appTitle)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(trip.destination)
                    .font(.system(.headline, design: .rounded))
                    .foregroundColor(.appPrimary)
                
                Text(formatDateRange(trip.startDate, trip.endDate))
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    private var tabControl: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                ForEach(0..<tabs.count, id: \.self) { index in
                    Button(action: { selectedTab = index }) {
                        VStack(spacing: 8) {
                            Text(tabs[index])
                                .font(.appSubheadline)
                                .foregroundColor(selectedTab == index ? .appPrimary : .textSecondary)
                            
                            Rectangle()
                                .fill(selectedTab == index ? Color.appPrimary : Color.clear)
                                .frame(height: 2)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 16)
    }
    
    private var overviewContent: some View {
        VStack(spacing: 16) {
            // Trip Stats
            tripStatsCard
            
            // Description
            if !trip.description.isEmpty {
                descriptionCard
            }
            
            // Quick Actions
            quickActionsCard
        }
    }
    
    private var tripStatsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Trip Overview")
                    .font(.appHeadline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                StatCard(
                    title: "Duration",
                    value: "\(getDuration()) days",
                    icon: "calendar",
                    color: .appPrimary
                )
                
                StatCard(
                    title: "Budget",
                    value: formatCurrency(trip.budget),
                    icon: "dollarsign.circle",
                    color: .appAccent
                )
                
                StatCard(
                    title: "Activities",
                    value: "\(trip.itinerary.count)",
                    icon: "list.bullet",
                    color: .appSecondary
                )
                
                StatCard(
                    title: "Tasks",
                    value: "\(trip.tasks.count)",
                    icon: "checkmark.circle",
                    color: .appPrimary
                )
            }
        }
        .padding(20)
        .cardStyle()
    }
    
    private var descriptionCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Description")
                    .font(.appHeadline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            Text(trip.description)
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(.textSecondary)
                .lineLimit(nil)
        }
        .padding(20)
        .cardStyle()
    }
    
    private var quickActionsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Quick Actions")
                    .font(.appHeadline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ActionButton(
                    title: "Add Expense",
                    icon: "plus.circle.fill",
                    color: .appSecondary
                ) { }
                
                ActionButton(
                    title: "Add Task",
                    icon: "plus.circle.fill",
                    color: .appPrimary
                ) { }
                
                ActionButton(
                    title: "Add Activity",
                    icon: "plus.circle.fill",
                    color: .appAccent
                ) { }
                
                ActionButton(
                    title: "Share Trip",
                    icon: "square.and.arrow.up",
                    color: .info
                ) { }
            }
        }
        .padding(20)
        .cardStyle()
    }
    
    private var itineraryContent: some View {
        VStack(spacing: 16) {
            ForEach(trip.itinerary, id: \.id) { item in
                ItineraryItemCard(item: item)
            }
            
            if trip.itinerary.isEmpty {
                EmptyStateView(
                    icon: "map",
                    title: "No Itinerary Yet",
                    subtitle: "Add activities and places to visit"
                )
            }
        }
    }
    
    private var expensesContent: some View {
        VStack(spacing: 16) {
            ForEach(trip.expenses, id: \.id) { expense in
                ExpenseRow(expense: expense)
            }
            
            if trip.expenses.isEmpty {
                EmptyStateView(
                    icon: "dollarsign.circle",
                    title: "No Expenses Yet",
                    subtitle: "Track your travel spending"
                )
            }
        }
    }
    
    private var tasksContent: some View {
        VStack(spacing: 16) {
            ForEach(trip.tasks, id: \.id) { task in
                TaskRow(task: task, viewModel: TaskViewModel())
            }
            
            if trip.tasks.isEmpty {
                EmptyStateView(
                    icon: "checkmark.circle",
                    title: "No Tasks Yet",
                    subtitle: "Add tasks to stay organized"
                )
            }
        }
    }
    
    private func formatDateRange(_ startDate: Date, _ endDate: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        
        let start = formatter.string(from: startDate)
        let end = formatter.string(from: endDate)
        
        return "\(start) - \(end)"
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = trip.currency
        return formatter.string(from: NSNumber(value: amount)) ?? "\(trip.currency) 0"
    }
    
    private func getDuration() -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: trip.startDate, to: trip.endDate)
        return max(1, (components.day ?? 0) + 1)
    }
}

struct ItineraryItemCard: View {
    let item: ItineraryItem
    
    var body: some View {
        HStack(spacing: 16) {
            // Category Icon
            Image(systemName: item.category.icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.appPrimary)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(Color.appPrimary.opacity(0.1))
                )
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.appSubheadline)
                    .foregroundColor(.textPrimary)
                
                if !item.description.isEmpty {
                    Text(item.description)
                        .font(.appCaption)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                
                HStack {
                    Text(item.location)
                        .font(.appCaption2)
                        .foregroundColor(.textTertiary)
                    
                    Spacer()
                    
                    Text(formatDate(item.date))
                        .font(.appCaption2)
                        .foregroundColor(.textTertiary)
                }
            }
            
            Spacer()
            
            // Completion Status
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 20))
                .foregroundColor(item.isCompleted ? .success : .textTertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .cardStyle()
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.appCaption)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.surfaceBackground)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .light))
                .foregroundColor(.textTertiary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.appHeadline)
                    .foregroundColor(.textSecondary)
                
                Text(subtitle)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.textTertiary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
        .cardStyle()
    }
}

#Preview {
    TripDetailView(trip: Trip(
        title: "Tokyo Adventure",
        destination: "Tokyo, Japan",
        startDate: Date(),
        endDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
        budget: 3500,
        currency: "USD",
        description: "An amazing journey through Japan's capital city"
    ))
}
