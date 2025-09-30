//
//  TripsView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct TripsView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    @State private var selectedSegment = 0
    @State private var isShowingAddTrip = false
    
    private let segments = ["Upcoming", "Current", "Past"]
    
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
                            ForEach(currentTrips, id: \.id) { trip in
                                NavigationLink(destination: TripDetailView(trip: trip)) {
                                    TripCard(trip: trip, viewModel: tripViewModel)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $isShowingAddTrip) {
            AddTripView()
                .environmentObject(tripViewModel)
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("My Trips")
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
                
                Text("\(tripViewModel.trips.count) total trips")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Button(action: { isShowingAddTrip = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.appPrimary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    private var segmentControl: some View {
        Picker("Trip Status", selection: $selectedSegment) {
            ForEach(0..<segments.count, id: \.self) { index in
                Text(segments[index]).tag(index)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var currentTrips: [Trip] {
        switch selectedSegment {
        case 0: return tripViewModel.upcomingTrips
        case 1: return tripViewModel.currentTrips
        case 2: return tripViewModel.pastTrips
        default: return []
        }
    }
}

struct TripCard: View {
    let trip: Trip
    let viewModel: TripViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.title)
                        .font(.appHeadline)
                        .foregroundColor(.textPrimary)
                    
                    Text(trip.destination)
                        .font(.appSubheadline)
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(formatDateRange(trip.startDate, trip.endDate))
                        .font(.appCaption)
                        .foregroundColor(.appPrimary)
                    
                    Text("\(viewModel.getDaysUntilTrip(trip)) days")
                        .font(.appCaption2)
                        .foregroundColor(.textTertiary)
                }
            }
            
            // Progress and Stats
            VStack(spacing: 12) {
                // Progress Bar
                if !trip.itinerary.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Itinerary Progress")
                                .font(.appCaption)
                                .foregroundColor(.textSecondary)
                            Spacer()
                            Text("\(Int(viewModel.getTripProgress(trip) * 100))%")
                                .font(.appCaption)
                                .foregroundColor(.appPrimary)
                        }
                        
                        ProgressView(value: viewModel.getTripProgress(trip))
                            .progressViewStyle(LinearProgressViewStyle(tint: .appPrimary))
                    }
                }
                
                // Stats
                HStack(spacing: 20) {
                    StatItem(
                        icon: "calendar",
                        value: "\(viewModel.getTripDuration(trip))",
                        label: "Days"
                    )
                    
                    StatItem(
                        icon: "dollarsign.circle",
                        value: formatCurrency(viewModel.getTripExpenseTotal(trip)),
                        label: "Spent"
                    )
                    
                    StatItem(
                        icon: "checkmark.circle",
                        value: "\(trip.tasks.filter { $0.isCompleted }.count)/\(trip.tasks.count)",
                        label: "Tasks"
                    )
                    
                    Spacer()
                }
            }
        }
        .padding(20)
        .cardStyle()
    }
    
    private func formatDateRange(_ startDate: Date, _ endDate: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        let start = formatter.string(from: startDate)
        let end = formatter.string(from: endDate)
        
        return "\(start) - \(end)"
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.appAccent)
            
            Text(value)
                .font(.appCaption)
                .foregroundColor(.textPrimary)
            
            Text(label)
                .font(.appCaption2)
                .foregroundColor(.textTertiary)
        }
    }
}

#Preview {
    TripsView()
        .environmentObject(TripViewModel())
}
