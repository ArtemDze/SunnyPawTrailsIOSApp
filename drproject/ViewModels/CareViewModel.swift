//
//  CareViewModel.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

@MainActor
@Observable
final class CareViewModel {
    var activeDog: DogProfile?
    var todayLogs: [CareTaskLog] = []
    var recentLogs: [CareTaskLog] = []
    var isLoading = true

    func load(context: ModelContext) {
        isLoading = true
        defer { isLoading = false }

        activeDog = context.activeDogProfile()

        guard let dog = activeDog else {
            todayLogs = []
            recentLogs = []
            return
        }

        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: .now)

        todayLogs = dog.careLogs.filter { calendar.isDate($0.completedAt, inSameDayAs: todayStart) }
        recentLogs = dog.careLogs
            .sorted { $0.completedAt > $1.completedAt }
            .prefix(10)
            .map { $0 }
    }

    func isCompleted(_ task: CareTaskType) -> Bool {
        todayLogs.contains { $0.taskType == task }
    }

    func completedCountToday() -> Int {
        Set(todayLogs.map(\.taskType)).count
    }

    func toggleTask(_ task: CareTaskType, context: ModelContext) {
        guard let dog = activeDog else { return }

        if let existing = todayLogs.first(where: { $0.taskType == task }) {
            context.delete(existing)
        } else {
            let log = CareTaskLog(taskType: task)
            log.dogProfile = dog
            context.insert(log)
        }
        try? context.save()
        load(context: context)
        NotificationCenter.default.post(name: .statsDidUpdate, object: nil)
    }

    var todayProgress: Double {
        guard !CareTaskType.allCases.isEmpty else { return 0 }
        return Double(completedCountToday()) / Double(CareTaskType.allCases.count)
    }

    var careStreak: Int {
        guard let dog = activeDog else { return 0 }
        let calendar = Calendar.current
        let minimum = CareConstants.streakMinimumTasks
        var streak = 0
        var day = calendar.startOfDay(for: .now)

        let todayCount = uniqueTasks(on: day, logs: dog.careLogs, calendar: calendar)
        if todayCount < minimum {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }

        while true {
            let count = uniqueTasks(on: day, logs: dog.careLogs, calendar: calendar)
            if count >= minimum {
                streak += 1
                guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
                day = previous
            } else {
                break
            }
        }
        return streak
    }

    private func uniqueTasks(on day: Date, logs: [CareTaskLog], calendar: Calendar) -> Int {
        Set(logs.filter { calendar.isDate($0.completedAt, inSameDayAs: day) }.map(\.taskType)).count
    }
}
