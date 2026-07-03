//
//  ProgramsViewModel.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

@MainActor
@Observable
final class ProgramsViewModel {
    var programs: [TrainingProgram] = []
    var isLoading = true
    var selectedCategory: ProgramCategory?
    private var completedLessonTitles: Set<String> = []

    func load(context: ModelContext) {
        isLoading = true
        defer { isLoading = false }

        let descriptor = FetchDescriptor<TrainingProgram>(
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        programs = (try? context.fetch(descriptor)) ?? []

        if let dog = context.activeDogProfile() {
            completedLessonTitles = Set(dog.sessions.map(\.lessonTitle))
        } else {
            let sessionDescriptor = FetchDescriptor<SessionRecord>()
            let sessions = (try? context.fetch(sessionDescriptor)) ?? []
            completedLessonTitles = Set(sessions.map(\.lessonTitle))
        }
    }

    var filteredPrograms: [TrainingProgram] {
        guard let selectedCategory else { return programs }
        return programs.filter { $0.category == selectedCategory }
    }

    func lessons(for program: TrainingProgram) -> [Lesson] {
        program.lessons.sorted { $0.orderIndex < $1.orderIndex }
    }

    func completedCount(for program: TrainingProgram) -> Int {
        lessons(for: program).filter { completedLessonTitles.contains($0.title) }.count
    }

    func progress(for program: TrainingProgram) -> Double {
        let lessons = lessons(for: program)
        guard !lessons.isEmpty else { return 0 }
        return Double(completedCount(for: program)) / Double(lessons.count)
    }

    func isLessonCompleted(_ lesson: Lesson) -> Bool {
        completedLessonTitles.contains(lesson.title)
    }

    func unlockNextLesson(after lesson: Lesson, context: ModelContext) {
        guard let program = lesson.program else { return }
        let sorted = lessons(for: program)
        if let index = sorted.firstIndex(where: { $0.id == lesson.id }),
           index + 1 < sorted.count {
            sorted[index + 1].isUnlocked = true
            try? context.save()
        }
    }
}
