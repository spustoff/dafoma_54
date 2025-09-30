//
//  TaskViewModel.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import SwiftUI

class TaskViewModel: ObservableObject {
    @Published var tasks: [TravelTask] = []
    @Published var selectedTask: TravelTask?
    @Published var isShowingAddTask = false
    @Published var isShowingTaskDetail = false
    @Published var selectedPriority: TaskPriority?
    @Published var selectedCategory: TaskCategory?
    @Published var selectedTrip: Trip?
    @Published var searchText = ""
    @Published var showCompletedTasks = true
    
    private let dataManager = DataManager.shared
    
    init() {
        loadTasks()
    }
    
    private func loadTasks() {
        tasks = dataManager.tasks
    }
    
    var filteredTasks: [TravelTask] {
        var filtered = tasks
        
        // Filter by completion status
        if !showCompletedTasks {
            filtered = filtered.filter { !$0.isCompleted }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by priority
        if let priority = selectedPriority {
            filtered = filtered.filter { $0.priority == priority }
        }
        
        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by trip
        if let trip = selectedTrip {
            filtered = filtered.filter { $0.tripId == trip.id }
        }
        
        return filtered.sorted { task1, task2 in
            // Sort by completion status first
            if task1.isCompleted != task2.isCompleted {
                return !task1.isCompleted && task2.isCompleted
            }
            
            // Then by priority
            let priorityOrder: [TaskPriority] = [.urgent, .high, .medium, .low]
            let priority1Index = priorityOrder.firstIndex(of: task1.priority) ?? priorityOrder.count
            let priority2Index = priorityOrder.firstIndex(of: task2.priority) ?? priorityOrder.count
            
            if priority1Index != priority2Index {
                return priority1Index < priority2Index
            }
            
            // Then by due date
            if let date1 = task1.dueDate, let date2 = task2.dueDate {
                return date1 < date2
            } else if task1.dueDate != nil {
                return true
            } else if task2.dueDate != nil {
                return false
            }
            
            // Finally by creation date
            return task1.createdAt < task2.createdAt
        }
    }
    
    var pendingTasks: [TravelTask] {
        return tasks.filter { !$0.isCompleted }
    }
    
    var completedTasks: [TravelTask] {
        return tasks.filter { $0.isCompleted }
    }
    
    var overdueTasks: [TravelTask] {
        let now = Date()
        return tasks.filter { task in
            !task.isCompleted &&
            task.dueDate != nil &&
            task.dueDate! < now
        }
    }
    
    var todayTasks: [TravelTask] {
        let calendar = Calendar.current
        let today = Date()
        
        return tasks.filter { task in
            !task.isCompleted &&
            task.dueDate != nil &&
            calendar.isDate(task.dueDate!, inSameDayAs: today)
        }
    }
    
    var upcomingTasks: [TravelTask] {
        let calendar = Calendar.current
        let today = Date()
        let nextWeek = calendar.date(byAdding: .day, value: 7, to: today) ?? today
        
        return tasks.filter { task in
            !task.isCompleted &&
            task.dueDate != nil &&
            task.dueDate! > today &&
            task.dueDate! <= nextWeek
        }
    }
    
    var tasksByCategory: [TaskCategory: [TravelTask]] {
        return Dictionary(grouping: filteredTasks) { $0.category }
    }
    
    var tasksByPriority: [TaskPriority: [TravelTask]] {
        return Dictionary(grouping: filteredTasks) { $0.priority }
    }
    
    func addTask(_ task: TravelTask) {
        dataManager.addTask(task)
        loadTasks()
    }
    
    func updateTask(_ task: TravelTask) {
        dataManager.updateTask(task)
        loadTasks()
    }
    
    func deleteTask(_ task: TravelTask) {
        dataManager.deleteTask(task)
        loadTasks()
    }
    
    func toggleTaskCompletion(_ task: TravelTask) {
        dataManager.toggleTaskCompletion(task)
        loadTasks()
    }
    
    func selectTask(_ task: TravelTask) {
        selectedTask = task
        isShowingTaskDetail = true
    }
    
    func getTasksForTrip(_ trip: Trip) -> [TravelTask] {
        return tasks.filter { $0.tripId == trip.id }
    }
    
    func getCompletionRate(_ trip: Trip) -> Double {
        let tripTasks = getTasksForTrip(trip)
        if tripTasks.isEmpty { return 0 }
        
        let completedCount = tripTasks.filter { $0.isCompleted }.count
        return Double(completedCount) / Double(tripTasks.count)
    }
    
    func getPendingTasksCount(_ trip: Trip) -> Int {
        return getTasksForTrip(trip).filter { !$0.isCompleted }.count
    }
    
    func getOverdueTasksCount(_ trip: Trip) -> Int {
        let now = Date()
        return getTasksForTrip(trip).filter { task in
            !task.isCompleted &&
            task.dueDate != nil &&
            task.dueDate! < now
        }.count
    }
    
    func getDaysUntilDue(_ task: TravelTask) -> Int? {
        guard let dueDate = task.dueDate else { return nil }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: dueDate)
        return components.day
    }
    
    func isTaskOverdue(_ task: TravelTask) -> Bool {
        guard let dueDate = task.dueDate else { return false }
        return !task.isCompleted && dueDate < Date()
    }
    
    func isTaskDueToday(_ task: TravelTask) -> Bool {
        guard let dueDate = task.dueDate else { return false }
        return Calendar.current.isDate(dueDate, inSameDayAs: Date())
    }
    
    func clearFilters() {
        selectedPriority = nil
        selectedCategory = nil
        selectedTrip = nil
        searchText = ""
    }
    
    func getProductivityScore() -> Double {
        let totalTasks = tasks.count
        if totalTasks == 0 { return 0 }
        
        let completedTasks = tasks.filter { $0.isCompleted }.count
        let overdueTasks = overdueTasks.count
        
        let completionRate = Double(completedTasks) / Double(totalTasks)
        let overdueRate = Double(overdueTasks) / Double(totalTasks)
        
        // Score based on completion rate minus penalty for overdue tasks
        return max(0, completionRate - (overdueRate * 0.5))
    }
}
