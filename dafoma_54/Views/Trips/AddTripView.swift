//
//  AddTripView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct AddTripView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var destination = ""
    @State private var startDate = Date()
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var budget: Double = 1000
    @State private var currency = "USD"
    @State private var description = ""
    @State private var generateSuggestions = true
    
    private let currencies = ["USD", "EUR", "GBP", "JPY", "CAD", "AUD"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                Text("Plan Your Next Adventure")
                    .font(.appTitle)
                    .foregroundColor(.textPrimary)
                            
                            Text("Create a new trip and let us help you organize it")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 20)
                        
                        // Form
                        VStack(spacing: 20) {
                            // Trip Title
                            FormField(title: "Trip Title") {
                                TextField("e.g., Tokyo Adventure", text: $title)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Destination
                            FormField(title: "Destination") {
                                TextField("e.g., Tokyo, Japan", text: $destination)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Dates
                            HStack(spacing: 16) {
                                FormField(title: "Start Date") {
                                    DatePicker("", selection: $startDate, displayedComponents: .date)
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .accentColor(.appPrimary)
                                }
                                
                                FormField(title: "End Date") {
                                    DatePicker("", selection: $endDate, displayedComponents: .date)
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .accentColor(.appPrimary)
                                }
                            }
                            
                            // Budget
                            HStack(spacing: 16) {
                                FormField(title: "Budget") {
                                    HStack {
                                        TextField("0", value: $budget, format: .number)
                                            .textFieldStyle(CustomTextFieldStyle())
                                            .keyboardType(.decimalPad)
                                    }
                                }
                                
                                FormField(title: "Currency") {
                                    Picker("Currency", selection: $currency) {
                                        ForEach(currencies, id: \.self) { curr in
                                            Text(curr).tag(curr)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .accentColor(.appPrimary)
                                }
                            }
                            
                            // Description
                            FormField(title: "Description (Optional)") {
                TextField("Tell us about your trip...", text: $description)
                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Smart Suggestions Toggle
                            VStack(alignment: .leading, spacing: 12) {
                    Toggle("Generate Smart Suggestions", isOn: $generateSuggestions)
                        .font(.appSubheadline)
                        .foregroundColor(.textPrimary)
                                    .toggleStyle(SwitchToggleStyle(tint: .appPrimary))
                                
                                if generateSuggestions {
                                    Text("We'll create personalized itinerary suggestions and travel tasks based on your destination and preferences.")
                                        .font(.appCaption)
                                        .foregroundColor(.textSecondary)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                        .padding(.horizontal, 20)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            Button("Create Trip") {
                                createTrip()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(title.isEmpty || destination.isEmpty)
                            
                            Button("Cancel") {
                                presentationMode.wrappedValue.dismiss()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    private func createTrip() {
        var newTrip = Trip(
            title: title,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            budget: budget,
            currency: currency,
            description: description
        )
        
        // Add smart suggestions if enabled
        if generateSuggestions {
            let suggestions = tripViewModel.generateSmartSuggestions(for: newTrip)
            newTrip.itinerary = suggestions
            
            let taskSuggestions = tripViewModel.generateTaskSuggestions(for: newTrip)
            newTrip.tasks = taskSuggestions
        }
        
        tripViewModel.addTrip(newTrip)
        presentationMode.wrappedValue.dismiss()
    }
}

struct FormField<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.appSubheadline)
                .foregroundColor(.textSecondary)
            
            content
        }
    }
}

#Preview {
    AddTripView()
        .environmentObject(TripViewModel())
}
