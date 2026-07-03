//
//  ProfileViewModel.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

@MainActor
@Observable
final class ProfileViewModel {
    var dogs: [DogProfile] = []
    var isLoading = true

    func load(context: ModelContext) {
        isLoading = true
        defer { isLoading = false }

        let descriptor = FetchDescriptor<DogProfile>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        dogs = (try? context.fetch(descriptor)) ?? []
    }

    func setActiveDog(_ dog: DogProfile, context: ModelContext) {
        context.setActiveDog(dog)
        try? context.save()
        load(context: context)
        NotificationCenter.default.post(name: .statsDidUpdate, object: nil)
    }

    func addDog(
        name: String,
        breed: String,
        age: Int,
        skillLevel: SkillLevel,
        photoData: Data?,
        context: ModelContext
    ) {
        let isFirst = dogs.isEmpty
        let dog = DogProfile(
            name: name,
            breed: breed,
            ageYears: age,
            skillLevel: skillLevel,
            photoData: photoData,
            isActive: isFirst
        )
        context.insert(dog)
        try? context.save()
        load(context: context)
    }

    func deleteDog(_ dog: DogProfile, context: ModelContext) {
        context.delete(dog)
        try? context.save()
        load(context: context)
    }

    var activeDog: DogProfile? {
        dogs.first { $0.isActive } ?? dogs.first
    }

    var allAchievements: [(AchievementType, Bool, Date?)] {
        let unlocked = activeDog?.achievements ?? []
        return AchievementType.allCases.map { type in
            let match = unlocked.first { $0.type == type }
            return (type, match != nil, match?.unlockedAt)
        }
    }
}
