//
//  CareModels.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

enum CareTaskType: String, Codable, CaseIterable, Identifiable {
    case morningWalk, feeding, freshWater, playTime, grooming, restTime

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morningWalk: return "Morning Walk"
        case .feeding: return "Feeding"
        case .freshWater: return "Fresh Water"
        case .playTime: return "Play Time"
        case .grooming: return "Grooming"
        case .restTime: return "Rest & Relax"
        }
    }

    var icon: String {
        switch self {
        case .morningWalk: return "figure.walk"
        case .feeding: return "fork.knife"
        case .freshWater: return "drop.fill"
        case .playTime: return "tennisball.fill"
        case .grooming: return "comb.fill"
        case .restTime: return "moon.zzz.fill"
        }
    }

    var accentName: String {
        switch self {
        case .morningWalk: return "teal"
        case .feeding: return "amber"
        case .freshWater: return "violet"
        case .playTime: return "coral"
        case .grooming: return "sage"
        case .restTime: return "violet"
        }
    }

    var tip: String {
        switch self {
        case .morningWalk: return "A 15–30 min walk before training helps your dog focus."
        case .feeding: return "Train before meals — a slightly hungry dog is more motivated."
        case .freshWater: return "Always have fresh water available, especially after activity."
        case .playTime: return "5–10 minutes of play builds bond and burns energy."
        case .grooming: return "Quick brush sessions keep coat healthy and build trust."
        case .restTime: return "Dogs need 12–14 hours of sleep. Respect quiet time."
        }
    }
}

@Model
final class CareTaskLog {
    var id: UUID
    var taskTypeRaw: String
    var completedAt: Date
    var note: String

    var dogProfile: DogProfile?

    var taskType: CareTaskType {
        get { CareTaskType(rawValue: taskTypeRaw) ?? .morningWalk }
        set { taskTypeRaw = newValue.rawValue }
    }

    init(taskType: CareTaskType, note: String = "") {
        self.id = UUID()
        self.taskTypeRaw = taskType.rawValue
        self.completedAt = .now
        self.note = note
    }
}
