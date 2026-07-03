//
//  HomeViewModel.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

struct WeakCommandItem: Identifiable {
    let id: UUID
    let command: CommandMasteryRecord
    let lesson: Lesson?
}

@MainActor
@Observable
final class HomeViewModel {
    var isLoading = true
    var activeDog: DogProfile?
    var todaysLesson: Lesson?
    var recommendedLessons: [Lesson] = []
    var weakCommandItems: [WeakCommandItem] = []
    var dailyTip: TrainingTip = TrainingTipService.dailyTip()
    var breedTip: TrainingTip?
    var weeklyGoal: Int = 6

    private var unlockedLessons: [Lesson] = []

    func load(context: ModelContext, weeklyGoalSessions: Int = 6) {
        isLoading = true
        weeklyGoal = weeklyGoalSessions
        defer { isLoading = false }

        activeDog = context.activeDogProfile()

        let lessonDescriptor = FetchDescriptor<Lesson>(
            sortBy: [SortDescriptor(\.orderIndex)]
        )
        let allLessons = (try? context.fetch(lessonDescriptor)) ?? []
        unlockedLessons = allLessons.filter(\.isUnlocked)

        let weakCommands = (activeDog?.masteries ?? [])
            .filter { $0.masteryLevel == .needsPractice }
            .sorted { $0.lastPracticed < $1.lastPracticed }
            .prefix(3)

        weakCommandItems = weakCommands.map { command in
            WeakCommandItem(
                id: command.id,
                command: command,
                lesson: lessonMatching(command: command.commandName, in: unlockedLessons)
            )
        }

        dailyTip = TrainingTipService.dailyTip()
        breedTip = TrainingTipService.tipForBreed(activeDog?.breed)

        todaysLesson = pickTodaysLesson(unlocked: unlockedLessons, allLessons: allLessons)
        if let today = todaysLesson {
            recommendedLessons = unlockedLessons.filter { $0.id != today.id }.prefix(4).map { $0 }
        } else {
            recommendedLessons = Array(unlockedLessons.prefix(4))
        }
    }

    private func lessonMatching(command: String, in lessons: [Lesson]) -> Lesson? {
        lessons.first { lesson in
            lesson.steps.contains { step in
                step.title.localizedCaseInsensitiveContains(command)
                    || command.localizedCaseInsensitiveContains(step.title)
            }
        }
    }

    private func pickTodaysLesson(unlocked: [Lesson], allLessons: [Lesson]) -> Lesson? {
        if let weak = weakCommandItems.first?.lesson {
            return weak
        }
        if let weakName = weakCommandItems.first?.command.commandName,
           let match = lessonMatching(command: weakName, in: unlocked) {
            return match
        }

        if let skill = activeDog?.skillLevel {
            let preferredDifficulty: Difficulty = switch skill {
            case .beginner: .easy
            case .intermediate: .medium
            case .advanced: .hard
            }
            if let match = unlocked.first(where: { $0.program?.difficulty == preferredDifficulty }) {
                return match
            }
        }

        return unlocked.first
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        let timeGreeting: String
        switch hour {
        case 5..<12: timeGreeting = "Good morning"
        case 12..<17: timeGreeting = "Good afternoon"
        case 17..<22: timeGreeting = "Good evening"
        default: timeGreeting = "Good night"
        }
        if let name = activeDog?.name {
            return "\(timeGreeting), \(name)!"
        }
        return "\(timeGreeting)!"
    }

    var streakDays: Int { activeDog?.streakCount ?? 0 }

    var streakText: String { "\(streakDays)" }

    var streakMilestoneProgress: Double {
        min(Double(streakDays) / 7.0, 1.0)
    }

    var weeklySessionCount: Int {
        guard let dog = activeDog else { return 0 }
        let weekStart = Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return dog.sessions.filter { $0.date >= weekStart }.count
    }

    var weeklySessionsText: String {
        "\(weeklySessionCount)/\(weeklyGoal)"
    }

    var careDoneTodayCount: Int {
        guard let dog = activeDog else { return 0 }
        let todayStart = Calendar.current.startOfDay(for: .now)
        return Set(
            dog.careLogs
                .filter { Calendar.current.isDate($0.completedAt, inSameDayAs: todayStart) }
                .map(\.taskType)
        ).count
    }

    var careDoneToday: String {
        "\(careDoneTodayCount)/\(CareTaskType.allCases.count)"
    }

    var totalTrainingMinutes: Int {
        guard let dog = activeDog else { return 0 }
        return dog.sessions.reduce(0) { $0 + $1.durationSeconds } / 60
    }
}
