//
//  ModelContext+ActiveDog.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

extension Notification.Name {
    static let statsDidUpdate = Notification.Name("statsDidUpdate")
}

enum CareConstants {
    static let streakMinimumTasks = 3
}

extension ModelContext {
    @MainActor
    func activeDogProfile() -> DogProfile? {
        let activeDescriptor = FetchDescriptor<DogProfile>(
            predicate: #Predicate { $0.isActive },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        if let dog = try? fetch(activeDescriptor).first {
            return dog
        }
        let allDescriptor = FetchDescriptor<DogProfile>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try? fetch(allDescriptor).first
    }

    @MainActor
    func setActiveDog(_ dog: DogProfile) {
        let allDescriptor = FetchDescriptor<DogProfile>()
        let allDogs = (try? fetch(allDescriptor)) ?? []
        for profile in allDogs {
            profile.isActive = profile.id == dog.id
        }
    }
}
