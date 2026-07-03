//
//  OnboardingComponents.swift
//  Sunny Paw Trails
//

import SwiftUI
import PhotosUI

// MARK: - Top progress bar

struct OnboardingProgressBar: View {
    let current: Int
    let total: Int

    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(current + 1) / Double(total)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Step \(current + 1) of \(total)")
                    .font(PawTypography.micro)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(PawTypography.micro)
                    .foregroundStyle(PawColors.tealDark)
                    .monospacedDigit()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.12))
                    Capsule()
                        .fill(PawColors.brandGradient)
                        .frame(width: max(geo.size.width * progress, 8))
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progress)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, PawSpacing.lg)
    }
}

// MARK: - Paw page indicator

struct OnboardingPawIndicator: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: PawSpacing.sm) {
            ForEach(0..<total, id: \.self) { index in
                Image(systemName: index <= current ? "pawprint.fill" : "pawprint")
                    .font(.system(size: index == current ? 20 : 14, weight: index == current ? .bold : .regular))
                    .foregroundStyle(index <= current ? PawColors.amberDark : Color.secondary.opacity(0.35))
                    .scaleEffect(index == current ? 1.25 : 1.0)
                    .offset(y: index == current ? -2 : 0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.65), value: current)
            }
        }
        .accessibilityLabel("Page \(current + 1) of \(total)")
    }
}

// MARK: - Welcome page

struct OnboardingWelcomePage: View {
    @State private var showContent = false

    private let features: [(icon: String, title: String, color: Color)] = [
        ("list.bullet.rectangle.fill", "Guided step-by-step lessons", PawColors.teal),
        ("hand.tap.fill", "Built-in clicker & haptics", PawColors.amber),
        ("flame.fill", "Streaks & achievements", PawColors.coral)
    ]

    var body: some View {
        VStack(spacing: PawSpacing.lg) {
            Spacer()

            ZStack {
                SunsetGlow()
                    .scaleEffect(0.7)
                    .offset(y: -40)

                MascotAvatar(size: 140)
                    .scaleEffect(showContent ? 1 : 0.6)
                    .opacity(showContent ? 1 : 0)
            }

            VStack(spacing: PawSpacing.sm) {
                Text("Welcome to")
                    .font(PawTypography.title)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    Text(L10n.appName)
                        .font(PawTypography.display)
                    StarCharmBadge(size: 22)
                }
                Text(L10n.appTagline)
                    .font(PawTypography.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PawSpacing.lg)
            }
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 20)

            VStack(spacing: PawSpacing.sm) {
                ForEach(Array(features.enumerated()), id: \.offset) { index, feature in
                    HStack(spacing: PawSpacing.sm) {
                        Image(systemName: feature.icon)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(feature.color)
                            .frame(width: 36, height: 36)
                            .background(feature.color.opacity(0.14), in: RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous))
                        Text(feature.title)
                            .font(PawTypography.callout)
                        Spacer()
                    }
                    .padding(PawSpacing.sm)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
                    .staggeredAppear(index: index + 2)
                }
            }
            .padding(.horizontal, PawSpacing.lg)
            .opacity(showContent ? 1 : 0)

            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.72)) {
                showContent = true
            }
        }
    }
}

// MARK: - Interactive clicker demo

struct OnboardingClickerDemoPage: View {
    @State private var demoReps = 0
    @State private var pulseScale: CGFloat = 1
    @State private var showSuccess = false

    private let targetReps = 5

    var body: some View {
        VStack(spacing: PawSpacing.lg) {
            Spacer()

            VStack(spacing: PawSpacing.xs) {
                Text("Try the Clicker")
                    .font(PawTypography.display)
                Text("Tap the button below — this is how you'll mark good behavior during training.")
                    .font(PawTypography.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PawSpacing.lg)
            }

            ZStack {
                if showSuccess {
                    VStack(spacing: PawSpacing.sm) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(PawColors.sage)
                            .symbolEffect(.bounce, value: showSuccess)
                        Text("Perfect timing!")
                            .font(PawTypography.headline)
                            .foregroundStyle(PawColors.sage)
                    }
                    .transition(.scale.combined(with: .opacity))
                }

                Button {
                    demoReps += 1
                    HapticService.selection()
                    AudioService.shared.playClicker()
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) { pulseScale = 1.1 }
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6).delay(0.08)) { pulseScale = 1.0 }

                    if demoReps >= targetReps {
                        HapticService.success()
                        AudioService.shared.playSuccessCue()
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.65)) {
                            showSuccess = true
                        }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(PawColors.heroGradient)
                            .frame(width: 160, height: 160)
                            .shadow(color: PawColors.amber.opacity(0.35), radius: 16, y: 8)
                        VStack(spacing: 6) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(.white)
                            Text("\(demoReps)/\(targetReps)")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                        }
                    }
                    .scaleEffect(pulseScale)
                }
                .buttonStyle(.plain)
                .opacity(showSuccess ? 0.3 : 1)
                .disabled(showSuccess)
            }
            .frame(height: 200)

            CardView(padding: PawSpacing.sm) {
                HStack(spacing: PawSpacing.sm) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(PawColors.amber)
                    Text("Mark the behavior instantly, then reward with a treat. Timing is everything!")
                        .font(PawTypography.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, PawSpacing.lg)

            Spacer()
        }
    }
}

// MARK: - Progress preview page

struct OnboardingProgressPage: View {
    @State private var animateStats = false

    var body: some View {
        VStack(spacing: PawSpacing.lg) {
            Spacer()

            VStack(spacing: PawSpacing.xs) {
                Text("Watch Progress Grow")
                    .font(PawTypography.display)
                Text("Every session builds streaks, unlocks achievements, and tracks command mastery.")
                    .font(PawTypography.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PawSpacing.lg)
            }

            CardView {
                HStack(spacing: PawSpacing.lg) {
                    ProgressRing(
                        progress: animateStats ? 0.72 : 0,
                        lineWidth: 10,
                        size: 110,
                        label: "Weekly",
                        subtitle: animateStats ? "4/6" : "0/6"
                    )
                    VStack(spacing: PawSpacing.sm) {
                        previewStat("7", "Day Streak", "flame.fill", PawColors.coral)
                        previewStat("12", "Sessions", "figure.walk", PawColors.teal)
                    }
                }
            }
            .padding(.horizontal, PawSpacing.lg)

            HStack(spacing: PawSpacing.sm) {
                achievementPreview("First Steps", "pawprint.fill", PawColors.amber)
                achievementPreview("Week Warrior", "flame.fill", PawColors.coral)
                achievementPreview("Command Expert", "star.circle.fill", PawColors.sage)
            }
            .padding(.horizontal, PawSpacing.lg)
            .opacity(animateStats ? 1 : 0)
            .offset(y: animateStats ? 0 : 16)

            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.75).delay(0.2)) {
                animateStats = true
            }
        }
    }

    private func previewStat(_ value: String, _ label: String, _ icon: String, _ tint: Color) -> some View {
        HStack(spacing: PawSpacing.xs) {
            Image(systemName: icon).foregroundStyle(tint)
            VStack(alignment: .leading, spacing: 1) {
                Text(value).font(PawTypography.headline)
                Text(label).font(PawTypography.micro).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PawSpacing.sm)
        .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous))
    }

    private func achievementPreview(_ title: String, _ icon: String, _ tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(tint)
                .frame(width: 52, height: 52)
                .background(tint.opacity(0.14), in: Circle())
            Text(title)
                .font(PawTypography.micro)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Breed card

struct BreedCard: View {
    let breed: DogBreed
    let isSelected: Bool
    let action: () -> Void

    private var icon: String {
        switch breed {
        case .labrador, .goldenRetriever: return "figure.run"
        case .germanShepherd, .husky: return "wind"
        case .bulldog, .corgi: return "heart.fill"
        case .poodle, .beagle: return "nose.fill"
        case .mixed, .other: return "pawprint.fill"
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(isSelected ? .white : PawColors.tealDark)
                    .frame(width: 44, height: 44)
                    .background(isSelected ? AnyShapeStyle(PawColors.brandGradient) : AnyShapeStyle(PawColors.teal.opacity(0.12)), in: Circle())
                Text(breed.displayName)
                    .font(PawTypography.micro)
                    .foregroundStyle(isSelected ? PawColors.tealDark : .secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(width: 80)
            }
            .padding(.vertical, PawSpacing.xs)
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isSelected)
        }
        .buttonStyle(SpringButtonStyle())
    }
}

// MARK: - Skill level card

struct SkillLevelCard: View {
    let level: SkillLevel
    let isSelected: Bool
    let action: () -> Void

    private var description: String {
        switch level {
        case .beginner: return "New to training"
        case .intermediate: return "Knows basics"
        case .advanced: return "Ready for tricks"
        }
    }

    private var icon: String {
        switch level {
        case .beginner: return "leaf.fill"
        case .intermediate: return "star.fill"
        case .advanced: return "bolt.fill"
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: PawSpacing.sm) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(isSelected ? .white : PawColors.amberDark)
                    .frame(width: 44, height: 44)
                    .background(isSelected ? PawColors.amber : PawColors.amber.opacity(0.14), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.displayName).font(PawTypography.headline)
                    Text(description).font(PawTypography.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(PawColors.sage)
                }
            }
            .padding(PawSpacing.sm)
            .background(isSelected ? PawColors.amber.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous)
                    .strokeBorder(isSelected ? PawColors.amber.opacity(0.4) : Color.secondary.opacity(0.15), lineWidth: 1)
            }
        }
        .buttonStyle(SpringButtonStyle())
    }
}

// MARK: - Dog setup page

struct OnboardingDogSetupPage: View {
    @Binding var dogName: String
    @Binding var selectedBreed: DogBreed
    @Binding var ageYears: Int
    @Binding var skillLevel: SkillLevel
    @Binding var selectedPhoto: PhotosPickerItem?
    @Binding var photoData: Data?

    private var previewName: String {
        let trimmed = dogName.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Your pup" : trimmed
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: PawSpacing.lg) {
                VStack(spacing: PawSpacing.xs) {
                    Text("Meet Your Pup")
                        .font(PawTypography.display)
                    Text("We'll tailor lessons to match their profile.")
                        .font(PawTypography.body)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, PawSpacing.sm)

                livePreviewCard

                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    ZStack {
                        Circle()
                            .strokeBorder(PawColors.brandGradient, lineWidth: 3)
                            .frame(width: 108, height: 108)
                        if let photoData, let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 96, height: 96)
                                .clipShape(Circle())
                        } else {
                            VStack(spacing: 4) {
                                Image(systemName: "camera.fill")
                                    .font(.title2)
                                Text("Add Photo")
                                    .font(PawTypography.caption)
                            }
                            .foregroundStyle(PawColors.tealDark)
                            .frame(width: 96, height: 96)
                            .background(PawColors.teal.opacity(0.12), in: Circle())
                        }
                    }
                }
                .onChange(of: selectedPhoto) { _, item in
                    Task { photoData = try? await item?.loadTransferable(type: Data.self) }
                }

                VStack(alignment: .leading, spacing: PawSpacing.xs) {
                    Text("Name").font(PawTypography.captionBold).foregroundStyle(.secondary)
                    TextField("e.g. Max, Luna, Buddy…", text: $dogName)
                        .font(PawTypography.headline)
                        .padding(PawSpacing.sm)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
                }
                .padding(.horizontal, PawSpacing.lg)

                VStack(alignment: .leading, spacing: PawSpacing.sm) {
                    Text("Breed").font(PawTypography.captionBold).foregroundStyle(.secondary)
                        .padding(.horizontal, PawSpacing.lg)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: PawSpacing.sm) {
                            ForEach(DogBreed.allCases) { breed in
                                BreedCard(breed: breed, isSelected: selectedBreed == breed) {
                                    withAnimation(.spring(response: 0.3)) { selectedBreed = breed }
                                    HapticService.selection()
                                }
                            }
                        }
                        .padding(.horizontal, PawSpacing.lg)
                    }
                }

                VStack(alignment: .leading, spacing: PawSpacing.sm) {
                    Text("Age").font(PawTypography.captionBold).foregroundStyle(.secondary)
                    HStack {
                        Button {
                            if ageYears > 0 { ageYears -= 1; HapticService.selection() }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(ageYears > 0 ? PawColors.tealDark : .secondary.opacity(0.3))
                        }
                        .disabled(ageYears == 0)

                        Text("\(ageYears) year\(ageYears == 1 ? "" : "s") old")
                            .font(PawTypography.headline)
                            .frame(maxWidth: .infinity)

                        Button {
                            if ageYears < 20 { ageYears += 1; HapticService.selection() }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(PawColors.amberDark)
                        }
                        .disabled(ageYears >= 20)
                    }
                    .padding(PawSpacing.sm)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
                }
                .padding(.horizontal, PawSpacing.lg)

                VStack(alignment: .leading, spacing: PawSpacing.sm) {
                    Text("Skill Level").font(PawTypography.captionBold).foregroundStyle(.secondary)
                    VStack(spacing: PawSpacing.xs) {
                        ForEach(SkillLevel.allCases) { level in
                            SkillLevelCard(level: level, isSelected: skillLevel == level) {
                                withAnimation(.spring(response: 0.3)) { skillLevel = level }
                                HapticService.selection()
                            }
                        }
                    }
                }
                .padding(.horizontal, PawSpacing.lg)
                .padding(.bottom, PawSpacing.md)
            }
        }
    }

    private var livePreviewCard: some View {
        HeroCard {
            HStack(spacing: PawSpacing.md) {
                Group {
                    if let photoData, let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "dog.fill")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                .frame(width: 52, height: 52)
                .background(.white.opacity(0.2), in: Circle())
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(previewName)'s Plan")
                        .font(PawTypography.headline)
                        .foregroundStyle(.white)
                    Text("\(selectedBreed.displayName) · \(skillLevel.displayName)")
                        .font(PawTypography.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    Label("First lesson unlocked", systemImage: "checkmark.circle.fill")
                        .font(PawTypography.micro)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
            }
        }
        .padding(.horizontal, PawSpacing.lg)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: dogName)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: selectedBreed)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: skillLevel)
    }
}
