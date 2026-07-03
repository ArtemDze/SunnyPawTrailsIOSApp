//
//  SampleDataService.swift
//  Sunny Paw Trails
//

import Foundation
import SwiftData

enum SampleDataService {
    static let seedKey = "pawproSampleDataSeeded"

    @MainActor
    static func seedIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: seedKey) else { return }

        let programs = buildPrograms()
        programs.forEach { context.insert($0) }

        // Default dog for immediate demo experience
        let demoDog = DogProfile(
            name: "Buddy",
            breed: DogBreed.goldenRetriever.displayName,
            ageYears: 2,
            skillLevel: .beginner,
            isActive: true
        )
        demoDog.streakCount = 3
        demoDog.lastTrainingDate = Calendar.current.date(byAdding: .day, value: -1, to: .now)
        context.insert(demoDog)

        // Sample mastery records
        let commands = ["Sit", "Stay", "Come", "Down", "Heel", "Leave It", "Shake", "Roll Over"]
        for (index, cmd) in commands.enumerated() {
            let level: MasteryLevel = index < 2 ? .mastered : (index < 5 ? .learning : .needsPractice)
            let record = CommandMasteryRecord(commandName: cmd, masteryLevel: level)
            record.dogProfile = demoDog
            context.insert(record)
        }

        // Sample session history (last 14 days)
        for dayOffset in 0..<10 {
            let date = Calendar.current.date(byAdding: .day, value: -dayOffset, to: .now) ?? .now
            let session = SessionRecord(
                lessonTitle: "Sit & Stay Basics",
                programTitle: "Basic Obedience",
                durationSeconds: Int.random(in: 300...900),
                commandsCompleted: Int.random(in: 3...6),
                repsCompleted: Int.random(in: 15...40),
                masteredCount: Int.random(in: 0...2),
                needsPracticeCount: Int.random(in: 0...1)
            )
            session.date = date
            session.dogProfile = demoDog
            context.insert(session)
        }

        let achievement = UnlockedAchievement(type: .firstSession)
        achievement.dogProfile = demoDog
        context.insert(achievement)

        try? context.save()
        UserDefaults.standard.set(true, forKey: seedKey)
    }

    @MainActor
    private static func buildPrograms() -> [TrainingProgram] {
        let basic = TrainingProgram(
            title: "Basic Obedience",
            category: .basicObedience,
            difficulty: .easy,
            programDescription: "Foundation commands every dog should know — sit, stay, come, and down.",
            sortOrder: 0
        )
        basic.lessons = [
            makeLesson("Sit & Stay Basics", "Master the sit command and short stays.", 10, 0, true, basic, [
                ("Get Attention", "Hold a treat near your dog's nose and slowly move it up.", 5),
                ("Sit Command", "Say 'Sit' as their bottom touches the ground. Reward immediately.", 8),
                ("Hold Stay", "Ask for a stay, take one step back, then return and reward.", 6)
            ]),
            makeLesson("Come When Called", "Build a reliable recall in low-distraction environments.", 12, 1, true, basic, [
                ("Name Recognition", "Say your dog's name cheerfully. Reward eye contact.", 5),
                ("Short Recall", "Take 2 steps away, say 'Come!', reward on arrival.", 8),
                ("Longer Distance", "Increase distance gradually. Always reward generously.", 6)
            ]),
            makeLesson("Down Command", "Teach a calm down position for impulse control.", 10, 2, false, basic, [
                ("Lure Down", "Lure from sit position down to the floor with a treat.", 6),
                ("Verbal Cue", "Add the 'Down' verbal cue as they follow the lure.", 8),
                ("Duration", "Build duration — reward for staying down 5+ seconds.", 5)
            ])
        ]

        let leash = TrainingProgram(
            title: "Leash Manners",
            category: .leashTraining,
            difficulty: .medium,
            programDescription: "Stop pulling and walk calmly by your side.",
            sortOrder: 1
        )
        leash.lessons = [
            makeLesson("Loose Leash Walking", "Walk without pulling using reward-based techniques.", 15, 0, true, leash, [
                ("Equipment Check", "Use a front-clip harness or flat collar. Keep treats handy.", 3),
                ("Reward Position", "Reward when your dog is beside you with a loose leash.", 10),
                ("Change Direction", "Turn away when they pull. Reward when they catch up.", 8)
            ]),
            makeLesson("Heel Training", "Walk precisely at your left side on cue.", 12, 1, false, leash, [
                ("Heel Position", "Lure your dog to your left side. Say 'Heel'.", 6),
                ("Step Together", "Take 3 steps together. Reward in position.", 8),
                ("Distractions", "Practice with mild distractions nearby.", 6)
            ])
        ]

        let tricks = TrainingProgram(
            title: "Fun Tricks",
            category: .tricks,
            difficulty: .medium,
            programDescription: "Impress friends with shake, spin, and roll over.",
            sortOrder: 2
        )
        tricks.lessons = [
            makeLesson("Shake Paw", "A classic trick that's easy to teach.", 8, 0, true, tricks, [
                ("Paw Lift", "Gently touch their paw. Reward any lift.", 5),
                ("Add Cue", "Say 'Shake' as they offer their paw.", 8),
                ("Polish", "Only reward full paw shakes. Fade the lure.", 5)
            ]),
            makeLesson("Spin", "Teach your dog to spin in a circle on cue.", 8, 1, false, tricks, [
                ("Lure Circle", "Lure nose in a circle with a treat.", 6),
                ("Verbal Cue", "Add 'Spin' as they follow the lure.", 6),
                ("Both Directions", "Teach spin both clockwise and counter-clockwise.", 5)
            ])
        ]

        let behavior = TrainingProgram(
            title: "Behavior Fixes",
            category: .behaviorFixes,
            difficulty: .hard,
            programDescription: "Address jumping, barking, and resource guarding.",
            sortOrder: 3
        )
        behavior.lessons = [
            makeLesson("Stop Jumping", "Replace jumping with a calm sit greeting.", 12, 0, true, behavior, [
                ("Ignore Jumps", "Turn away when they jump. No eye contact.", 5),
                ("Reward Four Paws", "Only greet when all four paws are on the floor.", 8),
                ("Guest Practice", "Practice with family members as 'guests'.", 6)
            ]),
            makeLesson("Quiet Command", "Reduce excessive barking with a 'Quiet' cue.", 10, 1, false, behavior, [
                ("Capture Quiet", "Mark and reward moments of silence.", 6),
                ("Add Cue", "Say 'Quiet' then reward silence.", 8),
                ("Trigger Practice", "Practice with common bark triggers.", 5)
            ])
        ]

        return [basic, leash, tricks, behavior]
    }

    private static func makeLesson(
        _ title: String,
        _ desc: String,
        _ minutes: Int,
        _ order: Int,
        _ unlocked: Bool,
        _ program: TrainingProgram,
        _ stepData: [(String, String, Int)]
    ) -> Lesson {
        let lesson = Lesson(
            title: title,
            lessonDescription: desc,
            estimatedMinutes: minutes,
            orderIndex: order,
            isUnlocked: unlocked,
            videoThumbnailName: "list.bullet.rectangle.fill"
        )
        lesson.program = program
        lesson.steps = stepData.enumerated().map { index, data in
            let step = TrainingStep(
                title: data.0,
                instruction: data.1,
                orderIndex: index,
                targetReps: data.2
            )
            step.lesson = lesson
            return step
        }
        return lesson
    }
}
