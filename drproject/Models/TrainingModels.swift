//
//  TrainingModels.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

@Model
final class TrainingProgram {
    var id: UUID
    var title: String
    var categoryRaw: String
    var difficultyRaw: String
    var programDescription: String
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \Lesson.program)
    var lessons: [Lesson]

    var category: ProgramCategory {
        get { ProgramCategory(rawValue: categoryRaw) ?? .basicObedience }
        set { categoryRaw = newValue.rawValue }
    }

    var difficulty: Difficulty {
        get { Difficulty(rawValue: difficultyRaw) ?? .easy }
        set { difficultyRaw = newValue.rawValue }
    }

    init(
        title: String,
        category: ProgramCategory,
        difficulty: Difficulty,
        programDescription: String,
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.title = title
        self.categoryRaw = category.rawValue
        self.difficultyRaw = difficulty.rawValue
        self.programDescription = programDescription
        self.sortOrder = sortOrder
        self.lessons = []
    }
}

@Model
final class Lesson {
    var id: UUID
    var title: String
    var lessonDescription: String
    var estimatedMinutes: Int
    var orderIndex: Int
    var isUnlocked: Bool
    var videoThumbnailName: String

    var program: TrainingProgram?

    @Relationship(deleteRule: .cascade, inverse: \TrainingStep.lesson)
    var steps: [TrainingStep]

    init(
        title: String,
        lessonDescription: String,
        estimatedMinutes: Int,
        orderIndex: Int,
        isUnlocked: Bool = false,
        videoThumbnailName: String = "list.bullet.rectangle.fill"
    ) {
        self.id = UUID()
        self.title = title
        self.lessonDescription = lessonDescription
        self.estimatedMinutes = estimatedMinutes
        self.orderIndex = orderIndex
        self.isUnlocked = isUnlocked
        self.videoThumbnailName = videoThumbnailName
        self.steps = []
    }
}

@Model
final class TrainingStep {
    var id: UUID
    var title: String
    var instruction: String
    var orderIndex: Int
    var targetReps: Int
    var lesson: Lesson?

    init(title: String, instruction: String, orderIndex: Int, targetReps: Int = 5) {
        self.id = UUID()
        self.title = title
        self.instruction = instruction
        self.orderIndex = orderIndex
        self.targetReps = targetReps
    }
}

@Model
final class SessionRecord {
    var id: UUID
    var date: Date
    var durationSeconds: Int
    var lessonTitle: String
    var programTitle: String
    var commandsCompleted: Int
    var repsCompleted: Int
    var masteredCount: Int
    var needsPracticeCount: Int

    var dogProfile: DogProfile?
    var noteText: String = ""
    var moodRaw: String = ""

    var mood: SessionMood? {
        get {
            let raw = moodRaw
            guard !raw.isEmpty else { return nil }
            return SessionMood(rawValue: raw)
        }
        set { moodRaw = newValue?.rawValue ?? "" }
    }

    init(
        lessonTitle: String,
        programTitle: String,
        durationSeconds: Int,
        commandsCompleted: Int,
        repsCompleted: Int,
        masteredCount: Int = 0,
        needsPracticeCount: Int = 0,
        noteText: String = "",
        mood: SessionMood? = nil
    ) {
        self.id = UUID()
        self.date = .now
        self.durationSeconds = durationSeconds
        self.lessonTitle = lessonTitle
        self.programTitle = programTitle
        self.commandsCompleted = commandsCompleted
        self.repsCompleted = repsCompleted
        self.masteredCount = masteredCount
        self.needsPracticeCount = needsPracticeCount
        self.noteText = noteText
        self.moodRaw = mood?.rawValue ?? ""
    }
}

@Model
final class CommandMasteryRecord {
    var id: UUID
    var commandName: String
    var masteryLevelRaw: String
    var lastPracticed: Date

    var dogProfile: DogProfile?

    var masteryLevel: MasteryLevel {
        get { MasteryLevel(rawValue: masteryLevelRaw) ?? .learning }
        set { masteryLevelRaw = newValue.rawValue }
    }

    init(commandName: String, masteryLevel: MasteryLevel = .learning) {
        self.id = UUID()
        self.commandName = commandName
        self.masteryLevelRaw = masteryLevel.rawValue
        self.lastPracticed = .now
    }
}

@Model
final class UnlockedAchievement {
    var id: UUID
    var typeRaw: String
    var unlockedAt: Date

    var dogProfile: DogProfile?

    var type: AchievementType {
        get { AchievementType(rawValue: typeRaw) ?? .firstSession }
        set { typeRaw = newValue.rawValue }
    }

    init(type: AchievementType) {
        self.id = UUID()
        self.typeRaw = type.rawValue
        self.unlockedAt = .now
    }
}
