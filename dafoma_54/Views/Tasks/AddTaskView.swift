//
//  AddTaskView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct AddTaskView: View {
    @EnvironmentObject var taskViewModel: TaskViewModel
    @EnvironmentObject var tripViewModel: TripViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var description = ""
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var priority: TaskPriority = .medium
    @State private var category: TaskCategory = .general
    @State private var selectedTrip: Trip?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text("Add Task")
                                .font(.appTitle)
                                .foregroundColor(.textPrimary)
                            
                            Text("Stay organized with your travel tasks")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 20)
                        
                        // Form
                        VStack(spacing: 20) {
                            // Title
                            FormField(title: "Task Title") {
                                TextField("e.g., Book flight tickets", text: $title)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Description
                            FormField(title: "Description (Optional)") {
                TextField("Additional details...", text: $description)
                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Priority and Category
                            HStack(spacing: 16) {
                                FormField(title: "Priority") {
                                    Picker("Priority", selection: $priority) {
                                        ForEach(TaskPriority.allCases, id: \.self) { p in
                                            HStack {
                                                Image(systemName: p.icon)
                                                    .foregroundColor(Color(hex: p.color))
                                                Text(p.rawValue)
                                            }.tag(p)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .accentColor(.appPrimary)
                                }
                                
                                FormField(title: "Category") {
                                    Picker("Category", selection: $category) {
                                        ForEach(TaskCategory.allCases, id: \.self) { cat in
                                            HStack {
                                                Image(systemName: cat.icon)
                                                Text(cat.rawValue)
                                            }.tag(cat)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .accentColor(.appPrimary)
                                }
                            }
                            
                            // Due Date
                            VStack(alignment: .leading, spacing: 12) {
                                Toggle("Set Due Date", isOn: $hasDueDate)
                                    .font(.appSubheadline)
                                    .foregroundColor(.textPrimary)
                                    .toggleStyle(SwitchToggleStyle(tint: .appPrimary))
                                
                                if hasDueDate {
                                    DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .accentColor(.appPrimary)
                                }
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
                        }
                        .padding(.horizontal, 20)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            Button("Add Task") {
                                addTask()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(title.isEmpty)
                            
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
    
    private func addTask() {
        var newTask = TravelTask(
            title: title,
            description: description,
            dueDate: hasDueDate ? dueDate : nil,
            priority: priority,
            category: category
        )
        
        newTask.tripId = selectedTrip?.id
        
        taskViewModel.addTask(newTask)
        presentationMode.wrappedValue.dismiss()
    }
}

#Preview {
    AddTaskView()
        .environmentObject(TaskViewModel())
        .environmentObject(TripViewModel())
}
