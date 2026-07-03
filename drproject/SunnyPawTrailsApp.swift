//
//  SunnyPawTrailsApp.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData

@main
struct SunnyPawTrailsApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            DogProfile.self,
            TrainingProgram.self,
            Lesson.self,
            TrainingStep.self,
            SessionRecord.self,
            CommandMasteryRecord.self,
            UnlockedAchievement.self,
            CareTaskLog.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .onAppear {
                    SampleDataService.seedIfNeeded(context: sharedModelContainer.mainContext)
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
