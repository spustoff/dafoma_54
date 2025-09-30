//
//  TasksView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct TasksView: View {
    @EnvironmentObject var taskViewModel: TaskViewModel
    @EnvironmentObject var tripViewModel: TripViewModel
    @State private var isShowingAddTask = false
    @State private var selectedSegment = 0
    
    private let segments = ["All", "Pending", "Completed"]
    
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
                            ForEach(currentTasks, id: \.id) { task in
                                TaskRow(task: task, viewModel: taskViewModel)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $isShowingAddTask) {
            AddTaskView()
                .environmentObject(taskViewModel)
                .environmentObject(tripViewModel)
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Tasks")
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
                
                Text("\(taskViewModel.pendingTasks.count) pending • \(taskViewModel.completedTasks.count) completed")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Button(action: { isShowingAddTask = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.appPrimary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    private var segmentControl: some View {
        Picker("Task Status", selection: $selectedSegment) {
            ForEach(0..<segments.count, id: \.self) { index in
                Text(segments[index]).tag(index)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var currentTasks: [TravelTask] {
        switch selectedSegment {
        case 0: return taskViewModel.filteredTasks
        case 1: return taskViewModel.pendingTasks
        case 2: return taskViewModel.completedTasks
        default: return []
        }
    }
}

struct TaskRow: View {
    let task: TravelTask
    let viewModel: TaskViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            // Completion Button
            Button(action: { viewModel.toggleTaskCompletion(task) }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(task.isCompleted ? .success : .textTertiary)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                // Title and Priority
                HStack {
                    Text(task.title)
                        .font(.appSubheadline)
                        .foregroundColor(task.isCompleted ? .textSecondary : .textPrimary)
                        .strikethrough(task.isCompleted)
                    
                    Spacer()
                    
                    // Priority Indicator
                    Image(systemName: task.priority.icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: task.priority.color))
                }
                
                // Description
                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.appCaption)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                
                // Metadata
                HStack(spacing: 12) {
                    // Category
                    HStack(spacing: 4) {
                        Image(systemName: task.category.icon)
                            .font(.system(size: 12))
                        Text(task.category.rawValue)
                            .font(.appCaption2)
                    }
                    .foregroundColor(.textTertiary)
                    
                    // Due Date
                    if let dueDate = task.dueDate {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 12))
                            Text(formatDueDate(dueDate))
                                .font(.appCaption2)
                        }
                        .foregroundColor(getDueDateColor(dueDate, isCompleted: task.isCompleted))
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .cardStyle()
        .opacity(task.isCompleted ? 0.7 : 1.0)
    }
    
    private func formatDueDate(_ date: Date) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
    }
    
    private func getDueDateColor(_ dueDate: Date, isCompleted: Bool) -> Color {
        if isCompleted { return .textTertiary }
        
        let calendar = Calendar.current
        let now = Date()
        
        if dueDate < now {
            return .error
        } else if calendar.isDateInToday(dueDate) {
            return .warning
        } else {
            return .textTertiary
        }
    }
}

#Preview {
    TasksView()
        .environmentObject(TaskViewModel())
        .environmentObject(TripViewModel())
}
