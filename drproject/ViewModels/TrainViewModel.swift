//
//  TrainViewModel.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class TrainViewModel {
    var lesson: Lesson?
    var currentStepIndex = 0
    var repCount = 0
    var totalRepsCompleted = 0
    var elapsedSeconds = 0
    var isSessionActive = false
    var isSessionComplete = false
    var isResting = false
    var restSecondsRemaining = 0
    var stepResults: [UUID: MasteryLevel] = [:]
    var timerTask: Task<Void, Never>?
    var restTask: Task<Void, Never>?

    let restDuration = 30

    var sortedSteps: [TrainingStep] {
        (lesson?.steps ?? []).sorted { $0.orderIndex < $1.orderIndex }
    }

    var currentStep: TrainingStep? {
        guard currentStepIndex < sortedSteps.count else { return nil }
        return sortedSteps[currentStepIndex]
    }

    var progress: Double {
        guard !sortedSteps.isEmpty else { return 0 }
        return Double(currentStepIndex) / Double(sortedSteps.count)
    }

    var formattedTime: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var restProgress: Double {
        guard restDuration > 0 else { return 0 }
        return 1.0 - Double(restSecondsRemaining) / Double(restDuration)
    }

    func startSession(with lesson: Lesson) {
        self.lesson = lesson
        currentStepIndex = 0
        repCount = 0
        totalRepsCompleted = 0
        elapsedSeconds = 0
        stepResults = [:]
        isSessionActive = true
        isSessionComplete = false
        isResting = false
        restSecondsRemaining = 0
        startTimer()
    }

    func startTimer() {
        timerTask?.cancel()
        timerTask = Task {
            while !Task.isCancelled && isSessionActive && !isSessionComplete {
                try? await Task.sleep(for: .seconds(1))
                if !Task.isCancelled { elapsedSeconds += 1 }
            }
        }
    }

    func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }

    func incrementRep(clickerEnabled: Bool, hapticsEnabled: Bool) {
        repCount += 1
        totalRepsCompleted += 1
        if hapticsEnabled { HapticService.selection() }
        if clickerEnabled { AudioService.shared.playClicker() }
    }

    func markStep(_ level: MasteryLevel, clickerEnabled: Bool, hapticsEnabled: Bool) {
        guard let step = currentStep, !isResting else { return }
        stepResults[step.id] = level
        if level == .mastered {
            if hapticsEnabled { HapticService.success() }
            if clickerEnabled { AudioService.shared.playSuccessCue() }
        } else {
            if hapticsEnabled { HapticService.warning() }
        }

        let hasMoreSteps = currentStepIndex + 1 < sortedSteps.count
        if hasMoreSteps {
            startRest()
        } else {
            advanceStep()
        }
    }

    func startRest() {
        isResting = true
        restSecondsRemaining = restDuration
        restTask?.cancel()
        restTask = Task {
            while !Task.isCancelled && restSecondsRemaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                if !Task.isCancelled { restSecondsRemaining -= 1 }
            }
            if !Task.isCancelled {
                isResting = false
                advanceStep()
            }
        }
    }

    func skipRest() {
        restTask?.cancel()
        restTask = nil
        isResting = false
        restSecondsRemaining = 0
        advanceStep()
    }

    func advanceStep() {
        repCount = 0
        if currentStepIndex + 1 < sortedSteps.count {
            currentStepIndex += 1
        } else {
            finishSession()
        }
    }

    func goToPreviousStep() {
        guard currentStepIndex > 0, !isResting else { return }
        currentStepIndex -= 1
        repCount = 0
    }

    func finishSession() {
        isSessionComplete = true
        isSessionActive = false
        isResting = false
        stopTimer()
        restTask?.cancel()
    }

    func saveSession(
        context: ModelContext,
        dog: DogProfile?,
        noteText: String = "",
        mood: SessionMood? = nil,
        weeklyGoalSessions: Int = 6
    ) {
        guard let lesson, let dog else { return }

        let mastered = stepResults.values.filter { $0 == .mastered }.count
        let needsPractice = stepResults.values.filter { $0 == .needsPractice }.count

        let record = SessionRecord(
            lessonTitle: lesson.title,
            programTitle: lesson.program?.title ?? "Training",
            durationSeconds: elapsedSeconds,
            commandsCompleted: stepResults.count,
            repsCompleted: totalRepsCompleted,
            masteredCount: mastered,
            needsPracticeCount: needsPractice,
            noteText: noteText.trimmingCharacters(in: .whitespacesAndNewlines),
            mood: mood
        )
        record.dogProfile = dog
        context.insert(record)

        for (stepID, level) in stepResults {
            if let step = sortedSteps.first(where: { $0.id == stepID }) {
                updateMastery(for: step.title, level: level, dog: dog, context: context)
            }
        }

        updateStreak(for: dog)
        checkAchievements(for: dog, newRecord: record, context: context, weeklyGoalSessions: weeklyGoalSessions)

        if let program = lesson.program {
            unlockNextInProgram(lesson: lesson, program: program, context: context)
        }

        try? context.save()
        NotificationCenter.default.post(name: .statsDidUpdate, object: nil)
    }

    private func updateMastery(for command: String, level: MasteryLevel, dog: DogProfile, context: ModelContext) {
        if let existing = dog.masteries.first(where: { $0.commandName == command }) {
            existing.masteryLevel = level
            existing.lastPracticed = .now
        } else {
            let record = CommandMasteryRecord(commandName: command, masteryLevel: level)
            record.dogProfile = dog
            context.insert(record)
        }
    }

    private func updateStreak(for dog: DogProfile) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        if let last = dog.lastTrainingDate {
            let lastDay = calendar.startOfDay(for: last)
            if calendar.isDate(lastDay, inSameDayAs: today) { return }
            if let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
               calendar.isDate(lastDay, inSameDayAs: yesterday) {
                dog.streakCount += 1
            } else {
                dog.streakCount = 1
            }
        } else {
            dog.streakCount = 1
        }
        dog.lastTrainingDate = .now
    }

    private func checkAchievements(
        for dog: DogProfile,
        newRecord: SessionRecord,
        context: ModelContext,
        weeklyGoalSessions: Int
    ) {
        func unlock(_ type: AchievementType) {
            guard !dog.achievements.contains(where: { $0.type == type }) else { return }
            let achievement = UnlockedAchievement(type: type)
            achievement.dogProfile = dog
            context.insert(achievement)
        }

        unlock(.firstSession)
        if dog.streakCount >= 7 { unlock(.streak7) }
        if dog.streakCount >= 30 { unlock(.streak30) }
        if dog.masteries.filter({ $0.masteryLevel == .mastered }).count >= 10 { unlock(.master10) }

        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        var weekSessions = dog.sessions.filter { $0.date >= weekStart }.count
        if !dog.sessions.contains(where: { $0.id == newRecord.id }) {
            weekSessions += 1
        }
        if weekSessions >= weeklyGoalSessions { unlock(.perfectWeek) }
    }

    private func unlockNextInProgram(lesson: Lesson, program: TrainingProgram, context: ModelContext) {
        let sorted = program.lessons.sorted { $0.orderIndex < $1.orderIndex }
        if let index = sorted.firstIndex(where: { $0.id == lesson.id }),
           index + 1 < sorted.count {
            sorted[index + 1].isUnlocked = true
        }
    }

    func cancelSession() {
        reset()
    }

    func reset() {
        stopTimer()
        restTask?.cancel()
        restTask = nil
        lesson = nil
        currentStepIndex = 0
        repCount = 0
        totalRepsCompleted = 0
        elapsedSeconds = 0
        isSessionActive = false
        isSessionComplete = false
        isResting = false
        restSecondsRemaining = 0
        stepResults = [:]
    }
}
