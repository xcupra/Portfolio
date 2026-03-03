//
//  TaskViewModel.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 24.01.2025.
//

import Foundation
import FirebaseFirestore
 
class TaskViewModel: ObservableObject {
    @Published var dailyTask: Tasks?
    @Published var isTaskCompleted: Bool = false
    
    
    @Published var totalCompletedTasks: Int = 0
    @Published var currentStreak: Int = 0
    
    private let db = Firestore.firestore()
    private let predefinedTasks: [Tasks] = [
        Tasks(id: "task1", title: "Walk 5,000 steps", description: "Take 5,000 steps in a day.", xp: 50, conditionValue: 5000),
        Tasks(id: "task2", title: "Walk 10,000 steps", description: "Take 10,000 steps in a day.", xp: 100, conditionValue: 10000),
        Tasks(id: "task3", title: "Walk 15,000 steps", description: "Take 15,000 steps in a day.", xp: 150, conditionValue: 15000)
    ]
    
    /// Načte aktuální denní úkol pro uživatele
    func selectDailyTask(for user: User) {
        let today = Calendar.current.startOfDay(for: Date())
        
        db.collection("completedTasks")
            .whereField("userId", isEqualTo: user.id!)
            .whereField("date", isEqualTo: Timestamp(date: today))
            .getDocuments { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error fetching completed tasks: \(error.localizedDescription)")
                    return
                }
                
                if let document = snapshot?.documents.first,
                   let taskId = document["taskId"] as? String,
                   let isCompleted = document["isCompleted"] as? Bool {
                    self.isTaskCompleted = isCompleted
                    self.fetchTask(with: taskId) // Úkol pro dnešek již existuje
                } else {
                    self.assignNewDailyTask(for: user, date: today) // Vytvoříme nový úkol
                }
            }
    }
    
    /// Vytvoří nový denní úkol pro uživatele
    private func assignNewDailyTask(for user: User, date: Date) {
        db.collection("task").getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                print("❌ Error fetching tasks: \(error.localizedDescription)")
                return
            }
            
            guard let tasks = snapshot?.documents.compactMap({ try? $0.data(as: Tasks.self) }) else { return }
            guard let randomTask = tasks.randomElement() else { return }
            
            self.dailyTask = randomTask
            self.isTaskCompleted = false // Nový úkol není dokončen
            
            let completedTaskData: [String: Any] = [
                "userId": user.id!,
                "taskId": randomTask.id,
                "date": Timestamp(date: date),
                "isCompleted": false
            ]
            
            self.db.collection("completedTasks").addDocument(data: completedTaskData) { error in
                if let error = error {
                    print("❌ Error creating daily task: \(error.localizedDescription)")
                } else {
                    print("✅ New daily task assigned: \(randomTask.title)")
                }
            }
        }
    }
    
    /// Načte úkol podle jeho ID
    private func fetchTask(with taskId: String) {
        db.collection("task").document(taskId).getDocument { [weak self] document, error in
            guard let self = self else { return }
            
            if let error = error {
                print("❌ Error fetching task: \(error.localizedDescription)")
                return
            }
            
            if let task = try? document?.data(as: Tasks.self) {
                self.dailyTask = task
            }
        }
    }
    
    /// Zkontroluje, zda byl úkol splněn
    func checkDailyTask(steps: Int, for user: User) {
        guard let task = dailyTask else { return }
        let today = Calendar.current.startOfDay(for: Date())
        
        db.collection("completedTasks")
            .whereField("userId", isEqualTo: user.id!)
            .whereField("taskId", isEqualTo: task.id)
            .whereField("date", isEqualTo: Timestamp(date: today))
            .getDocuments { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error checking task: \(error.localizedDescription)")
                    return
                }
                
                if let document = snapshot?.documents.first, let isCompleted = document["isCompleted"] as? Bool {
                    self.isTaskCompleted = isCompleted
                    if !isCompleted && steps >= task.conditionValue {
                        self.markTaskAsCompleted(for: user, taskId: task.id, documentId: document.documentID)
                    } else {
                        print("ℹ️ Daily task not yet completed.")
                    }
                }
            }
    }
    
    /// Označí úkol jako splněný
    private func markTaskAsCompleted(for user: User, taskId: String, documentId: String) {
        db.collection("completedTasks").document(documentId).updateData([
            "isCompleted": true
        ]) { error in
            if let error = error {
                print("❌ Error marking task as completed: \(error.localizedDescription)")
            } else {
                print("✅ Daily task marked as completed.")
                self.isTaskCompleted = true
                self.addXP(self.dailyTask?.xp ?? 0, for: user)
            }
        }
    }
    
    /// Přidá XP uživateli
    private func addXP(_ xp: Int, for user: User) {
        guard let userId = user.id else { return }
        
        db.collection("users").document(userId).updateData([
            "currentXp": FieldValue.increment(Int64(xp))
        ]) { error in
            if let error = error {
                print("❌ Error adding XP: \(error.localizedDescription)")
            } else {
                print("✅ \(xp) XP added to user.")
            }
        }
    }
    
    // metoda pro načtení počtu splněných úkolů a aktuálního streaku
        func fetchTaskStats(for user: User) {
            guard let userId = user.id else { return }
            db.collection("completedTasks")
                .whereField("userId", isEqualTo: userId)
                .whereField("isCompleted", isEqualTo: true)
                .getDocuments { [weak self] snapshot, error in
                    guard let self = self else { return }
                    
                    if let error = error {
                        print("❌ Error fetching completed task stats: \(error.localizedDescription)")
                        return
                    }
                    
                    let documents = snapshot?.documents ?? []
                    let total = documents.count
                    let dates = documents.compactMap { doc -> Date? in
                        guard let ts = doc.data()["date"] as? Timestamp else { return nil }
                        return ts.dateValue()
                    }

                    let streak = Self.calculateCurrentStreak(from: dates)
                    
                    DispatchQueue.main.async {
                        self.totalCompletedTasks = total
                        self.currentStreak = streak
                    }
                }
        }
        
        /// Metoda, která z pole splněných dnů (dates) zjistí, kolik **posledních dnů za sebou** uživatel plnil task.
        private static func calculateCurrentStreak(from dates: [Date]) -> Int {
            guard !dates.isEmpty else { return 0 }
            
            let dayStarts = dates.map { Calendar.current.startOfDay(for: $0) }
            
            let uniqueDays = Set(dayStarts)
            
            let sortedDays = uniqueDays.sorted(by: { $0 > $1 })
            
            
            let today = Calendar.current.startOfDay(for: Date())
            var streakCount = 0
            
            for i in 0..<sortedDays.count {
                let day = today.addingTimeInterval(Double(-86400 * i))
                if sortedDays.contains(day) {
                    streakCount += 1
                } else {
                    break
                }
            }
            
            return streakCount
        }
}
