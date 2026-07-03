//
//  Enums.swift
//  Sunny Paw Trails
//

import Foundation

enum SkillLevel: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case easy, medium, hard
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
}

enum ProgramCategory: String, Codable, CaseIterable, Identifiable {
    case basicObedience, leashTraining, tricks, behaviorFixes
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .basicObedience: return "Basic Obedience"
        case .leashTraining: return "Leash Training"
        case .tricks: return "Tricks"
        case .behaviorFixes: return "Behavior Fixes"
        }
    }

    var icon: String {
        switch self {
        case .basicObedience: return "hand.raised.fill"
        case .leashTraining: return "figure.walk"
        case .tricks: return "star.fill"
        case .behaviorFixes: return "heart.fill"
        }
    }
}

enum MasteryLevel: String, Codable, CaseIterable, Identifiable {
    case needsPractice, learning, mastered
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .needsPractice: return "Needs Practice"
        case .learning: return "Learning"
        case .mastered: return "Mastered"
        }
    }
}

enum AchievementType: String, Codable, CaseIterable, Identifiable {
    case firstSession, streak7, streak30, master10, perfectWeek
    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstSession: return "First Steps"
        case .streak7: return "Week Warrior"
        case .streak30: return "Monthly Master"
        case .master10: return "Command Expert"
        case .perfectWeek: return "Perfect Week"
        }
    }

    var icon: String {
        switch self {
        case .firstSession: return "pawprint.fill"
        case .streak7: return "flame.fill"
        case .streak30: return "crown.fill"
        case .master10: return "star.circle.fill"
        case .perfectWeek: return "checkmark.seal.fill"
        }
    }

    var description: String {
        switch self {
        case .firstSession: return "Complete your first training session"
        case .streak7: return "Train 7 days in a row"
        case .streak30: return "Maintain a 30-day streak"
        case .master10: return "Master 10 different commands"
        case .perfectWeek: return "Complete all weekly goals"
        }
    }
}

enum SessionMood: String, Codable, CaseIterable, Identifiable {
    case great, good, okay, tough
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .great: return "Great"
        case .good: return "Good"
        case .okay: return "Okay"
        case .tough: return "Tough"
        }
    }

    var icon: String {
        switch self {
        case .great: return "face.smiling.fill"
        case .good: return "hand.thumbsup.fill"
        case .okay: return "minus.circle.fill"
        case .tough: return "cloud.rain.fill"
        }
    }

    var colorName: String {
        switch self {
        case .great: return "sage"
        case .good: return "teal"
        case .okay: return "amber"
        case .tough: return "coral"
        }
    }
}

enum DogBreed: String, CaseIterable, Identifiable {
    case labrador, goldenRetriever, germanShepherd, bulldog, poodle
    case beagle, husky, corgi, mixed, other
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .labrador: return "Labrador Retriever"
        case .goldenRetriever: return "Golden Retriever"
        case .germanShepherd: return "German Shepherd"
        case .bulldog: return "Bulldog"
        case .poodle: return "Poodle"
        case .beagle: return "Beagle"
        case .husky: return "Siberian Husky"
        case .corgi: return "Corgi"
        case .mixed: return "Mixed Breed"
        case .other: return "Other"
        }
    }
}
