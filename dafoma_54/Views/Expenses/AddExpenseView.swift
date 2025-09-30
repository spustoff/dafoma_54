//
//  AddExpenseView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var expenseViewModel: ExpenseViewModel
    @EnvironmentObject var tripViewModel: TripViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var amount: Double = 0
    @State private var currency = "USD"
    @State private var category: ExpenseCategory = .miscellaneous
    @State private var date = Date()
    @State private var location = ""
    @State private var notes = ""
    @State private var selectedTrip: Trip?
    
    private let currencies = ["USD", "EUR", "GBP", "JPY", "CAD", "AUD"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text("Add Expense")
                                .font(.appTitle)
                                .foregroundColor(.textPrimary)
                            
                            Text("Track your travel spending")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 20)
                        
                        // Form
                        VStack(spacing: 20) {
                            // Title
                            FormField(title: "Expense Title") {
                                TextField("e.g., Dinner at restaurant", text: $title)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Amount and Currency
                            HStack(spacing: 16) {
                                FormField(title: "Amount") {
                                    TextField("0.00", value: $amount, format: .number)
                                        .textFieldStyle(CustomTextFieldStyle())
                                        .keyboardType(.decimalPad)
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
                            
                            // Category
                            FormField(title: "Category") {
                                Picker("Category", selection: $category) {
                                    ForEach(ExpenseCategory.allCases, id: \.self) { cat in
                                        HStack {
                                            Image(systemName: cat.icon)
                                            Text(cat.rawValue)
                                        }.tag(cat)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .accentColor(.appPrimary)
                            }
                            
                            // Date
                            FormField(title: "Date") {
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .datePickerStyle(CompactDatePickerStyle())
                                    .accentColor(.appPrimary)
                            }
                            
                            // Location
                            FormField(title: "Location (Optional)") {
                                TextField("e.g., Tokyo, Japan", text: $location)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Trip Association
                            FormField(title: "Associate with Trip (Optional)") {
                                Picker("Trip", selection: $selectedTrip) {
                                    Text("No Trip").tag(nil as Trip?)
                                    ForEach(tripViewModel.trips, id: \.id) { trip in
                                        Text(trip.title).tag(trip as Trip?)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .accentColor(.appPrimary)
                            }
                            
                            // Notes
                            FormField(title: "Notes (Optional)") {
                TextField("Additional details...", text: $notes)
                    .textFieldStyle(CustomTextFieldStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            Button("Add Expense") {
                                addExpense()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(title.isEmpty || amount <= 0)
                            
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
    
    private func addExpense() {
        var newExpense = Expense(
            title: title,
            amount: amount,
            currency: currency,
            category: category,
            date: date,
            location: location,
            notes: notes
        )
        
        newExpense.tripId = selectedTrip?.id
        
        expenseViewModel.addExpense(newExpense)
        presentationMode.wrappedValue.dismiss()
    }
}

#Preview {
    AddExpenseView()
        .environmentObject(ExpenseViewModel())
        .environmentObject(TripViewModel())
}
