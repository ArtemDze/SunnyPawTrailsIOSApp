//
//  TrainingTipService.swift
//  Sunny Paw Trails
//

import Foundation

struct TrainingTip: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    let icon: String
    let category: TipCategory
    let breeds: [String]

    init(id: String, title: String, body: String, icon: String, category: TipCategory, breeds: [String] = []) {
        self.id = id
        self.title = title
        self.body = body
        self.icon = icon
        self.category = category
        self.breeds = breeds
    }
}

enum TipCategory: String, CaseIterable, Identifiable {
    case fundamentals, motivation, health, breedSpecific, troubleshooting

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fundamentals: return "Fundamentals"
        case .motivation: return "Motivation"
        case .health: return "Health & Safety"
        case .breedSpecific: return "Breed Tips"
        case .troubleshooting: return "Troubleshooting"
        }
    }

    var icon: String {
        switch self {
        case .fundamentals: return "book.fill"
        case .motivation: return "sparkles"
        case .health: return "heart.fill"
        case .breedSpecific: return "pawprint.fill"
        case .troubleshooting: return "wrench.and.screwdriver.fill"
        }
    }
}

enum TrainingTipService {
    static let allTips: [TrainingTip] = [
        TrainingTip(
            id: "timing",
            title: "Perfect Timing",
            body: "Mark the behavior the instant it happens — then deliver the treat within 2 seconds. Late rewards confuse your dog about what they're being praised for.",
            icon: "timer",
            category: .fundamentals
        ),
        TrainingTip(
            id: "sessions-short",
            title: "Short Sessions Win",
            body: "Keep sessions to 5–10 minutes. Dogs learn faster with multiple short bursts than one long session. End on a success note every time.",
            icon: "clock.badge.checkmark",
            category: .fundamentals
        ),
        TrainingTip(
            id: "high-value",
            title: "High-Value Rewards",
            body: "Use special treats your dog only gets during training. Chicken, cheese, or freeze-dried liver work wonders for difficult commands outdoors.",
            icon: "gift.fill",
            category: .motivation
        ),
        TrainingTip(
            id: "consistency",
            title: "One Cue, One Meaning",
            body: "Everyone in the household must use the same word and hand signal for each command. Mixed signals are the #1 reason dogs seem 'stubborn'.",
            icon: "person.3.fill",
            category: .fundamentals
        ),
        TrainingTip(
            id: "distraction-ladder",
            title: "Distraction Ladder",
            body: "Master a command indoors first, then in the yard, then on a quiet street, then at the park. Increase difficulty only after 8/10 successes at the current level.",
            icon: "stairs",
            category: .fundamentals
        ),
        TrainingTip(
            id: "puppy-social",
            title: "Socialization Window",
            body: "Expose puppies to new sounds, surfaces, people, and dogs before 16 weeks. Pair every new experience with treats to build positive associations.",
            icon: "figure.2.and.child.holdinghands",
            category: .health
        ),
        TrainingTip(
            id: "leash-pressure",
            title: "Loose Leash Basics",
            body: "Stop walking the moment the leash goes tight. Resume only when the leash slackens. Your dog learns that pulling never gets them where they want to go.",
            icon: "figure.walk.motion",
            category: .troubleshooting
        ),
        TrainingTip(
            id: "recall-emergency",
            title: "Emergency Recall",
            body: "Teach a special recall word used only for high-value rewards. Never call your dog to you for something unpleasant — it erodes trust in the cue.",
            icon: "megaphone.fill",
            category: .troubleshooting
        ),
        TrainingTip(
            id: "calm-energy",
            title: "Match Your Energy",
            body: "Excited dogs need calm handlers. Lower your voice, slow your movements, and reward stillness. High energy from you amplifies their arousal.",
            icon: "wind",
            category: .motivation
        ),
        TrainingTip(
            id: "rest-days",
            title: "Rest Days Matter",
            body: "Dogs consolidate learning during sleep. Alternate training days with play-only days. Overtraining leads to frustration and regression.",
            icon: "bed.double.fill",
            category: .health
        ),
        TrainingTip(
            id: "lab-energy",
            title: "Labrador Energy Outlet",
            body: "Labs thrive on retrieve games before training. A 10-minute fetch session burns excess energy so they can focus on obedience work.",
            icon: "tennisball.fill",
            category: .breedSpecific,
            breeds: ["Labrador Retriever"]
        ),
        TrainingTip(
            id: "gsd-mental",
            title: "German Shepherd Mental Work",
            body: "Shepherds need mental challenges as much as physical exercise. Puzzle feeders and scent games prevent destructive boredom behaviors.",
            icon: "brain.head.profile",
            category: .breedSpecific,
            breeds: ["German Shepherd"]
        ),
        TrainingTip(
            id: "husky-independence",
            title: "Husky Recall Reality",
            body: "Huskies are bred to run independently. Start recall training on a long line and never trust off-leash recall until proven in controlled environments.",
            icon: "snowflake",
            category: .breedSpecific,
            breeds: ["Siberian Husky"]
        ),
        TrainingTip(
            id: "corgi-herding",
            title: "Corgi Herding Instinct",
            body: "Corgis may nip heels when excited. Redirect to a toy and teach 'leave it' early. Never chase them — it triggers the herding chase response.",
            icon: "hare.fill",
            category: .breedSpecific,
            breeds: ["Corgi"]
        ),
        TrainingTip(
            id: "beagle-nose",
            title: "Beagle Nose Work",
            body: "Beagles are scent-driven. Use nose work and sniffing breaks as rewards during training. A tired nose equals a focused dog.",
            icon: "nose.fill",
            category: .breedSpecific,
            breeds: ["Beagle"]
        ),
        TrainingTip(
            id: "jumping-guests",
            title: "Stop Jumping on Guests",
            body: "Turn away and ignore jumping completely. Reward four paws on the floor. Ask guests to wait until your dog sits before petting.",
            icon: "arrow.down.circle.fill",
            category: .troubleshooting
        ),
        TrainingTip(
            id: "crate-positive",
            title: "Crate = Safe Space",
            body: "Feed meals in the crate, toss treats inside randomly, and never use it as punishment. The crate should feel like a den, not a jail.",
            icon: "house.fill",
            category: .health
        ),
        TrainingTip(
            id: "adolescent-regression",
            title: "Teenage Regression",
            body: "Dogs often regress around 6–18 months. This is normal. Go back to basics, shorten sessions, and increase reward value temporarily.",
            icon: "arrow.uturn.backward.circle.fill",
            category: .troubleshooting
        )
    ]

    static func dailyTip(for date: Date = .now) -> TrainingTip {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        return allTips[day % allTips.count]
    }

    static func tipForBreed(_ breed: String?) -> TrainingTip? {
        guard let breed, !breed.isEmpty else { return nil }
        return allTips.first { $0.breeds.contains(breed) }
    }

    static func tips(for category: TipCategory) -> [TrainingTip] {
        allTips.filter { $0.category == category }
    }

    static func tipsForSkill(_ level: SkillLevel) -> [TrainingTip] {
        switch level {
        case .beginner:
            return allTips.filter { ["timing", "sessions-short", "high-value", "consistency"].contains($0.id) }
        case .intermediate:
            return allTips.filter { ["distraction-ladder", "leash-pressure", "calm-energy", "recall-emergency"].contains($0.id) }
        case .advanced:
            return allTips.filter { $0.category == .troubleshooting || $0.category == .motivation }
        }
    }
}
