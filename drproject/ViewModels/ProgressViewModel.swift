//
//  ProgressViewModel.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

struct SessionChartPoint: Identifiable {
    let id = UUID()
    let date: Date
    let count: Int
    let minutes: Double
}

struct MasteryBreakdown: Identifiable {
    let id = UUID()
    let level: MasteryLevel
    let count: Int
}

@MainActor
@Observable
final class ProgressViewModel {
    var sessions: [SessionRecord] = []
    var masteries: [CommandMasteryRecord] = []
    var isLoading = true
    var weeklyGoal: Int = 6

    func load(context: ModelContext, weeklyGoalSessions: Int) {
        isLoading = true
        weeklyGoal = weeklyGoalSessions
        defer { isLoading = false }

        if let dog = context.activeDogProfile() {
            sessions = dog.sessions.sorted { $0.date > $1.date }
            masteries = dog.masteries.sorted { $0.commandName < $1.commandName }
        } else {
            let sessionDescriptor = FetchDescriptor<SessionRecord>(
                sortBy: [SortDescriptor(\.date, order: .reverse)]
            )
            sessions = (try? context.fetch(sessionDescriptor)) ?? []

            let masteryDescriptor = FetchDescriptor<CommandMasteryRecord>()
            masteries = (try? context.fetch(masteryDescriptor)) ?? []
        }
    }

    var chartData: [SessionChartPoint] {
        let calendar = Calendar.current
        let last14 = (0..<14).compactMap { offset -> Date? in
            calendar.date(byAdding: .day, value: -offset, to: calendar.startOfDay(for: .now))
        }.reversed()

        return last14.map { day in
            let daySessions = sessions.filter { calendar.isDate($0.date, inSameDayAs: day) }
            let totalMinutes = daySessions.reduce(0.0) { $0 + Double($1.durationSeconds) / 60.0 }
            return SessionChartPoint(date: day, count: daySessions.count, minutes: totalMinutes)
        }
    }

    var masteryBreakdown: [MasteryBreakdown] {
        MasteryLevel.allCases.compactMap { level in
            let count = masteries.filter { $0.masteryLevel == level }.count
            guard count > 0 else { return nil }
            return MasteryBreakdown(level: level, count: count)
        }
    }

    var weeklyProgress: Double {
        guard weeklyGoal > 0 else { return 0 }
        return min(Double(weeklySessionCount) / Double(weeklyGoal), 1.0)
    }

    var weeklySessionCount: Int {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return sessions.filter { $0.date >= weekStart }.count
    }

    var totalSessions: Int { sessions.count }
    var totalMinutes: Int { sessions.reduce(0) { $0 + $1.durationSeconds } / 60 }
    var totalReps: Int { sessions.reduce(0) { $0 + $1.repsCompleted } }
    var totalMasteredSteps: Int { sessions.reduce(0) { $0 + $1.masteredCount } }
    var totalNeedsPracticeSteps: Int { sessions.reduce(0) { $0 + $1.needsPracticeCount } }

    var recentSessions: [SessionRecord] {
        Array(sessions.prefix(10))
    }

    var journalEntries: [SessionRecord] {
        sessions.filter { !$0.noteText.isEmpty || !$0.moodRaw.isEmpty }
    }
}
