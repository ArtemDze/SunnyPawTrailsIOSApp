//
//  DogProfile.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

@Model
final class DogProfile {
    var id: UUID
    var name: String
    var breed: String
    var ageYears: Int
    var skillLevelRaw: String
    var photoData: Data?
    var createdAt: Date
    var isActive: Bool
    var streakCount: Int
    var lastTrainingDate: Date?

    @Relationship(deleteRule: .cascade, inverse: \SessionRecord.dogProfile)
    var sessions: [SessionRecord]

    @Relationship(deleteRule: .cascade, inverse: \CommandMasteryRecord.dogProfile)
    var masteries: [CommandMasteryRecord]

    @Relationship(deleteRule: .cascade, inverse: \UnlockedAchievement.dogProfile)
    var achievements: [UnlockedAchievement]

    @Relationship(deleteRule: .cascade, inverse: \CareTaskLog.dogProfile)
    var careLogs: [CareTaskLog]

    var skillLevel: SkillLevel {
        get { SkillLevel(rawValue: skillLevelRaw) ?? .beginner }
        set { skillLevelRaw = newValue.rawValue }
    }

    init(
        name: String,
        breed: String,
        ageYears: Int,
        skillLevel: SkillLevel = .beginner,
        photoData: Data? = nil,
        isActive: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.breed = breed
        self.ageYears = ageYears
        self.skillLevelRaw = skillLevel.rawValue
        self.photoData = photoData
        self.createdAt = .now
        self.isActive = isActive
        self.streakCount = 0
        self.lastTrainingDate = nil
        self.sessions = []
        self.masteries = []
        self.achievements = []
        self.careLogs = []
    }
}
