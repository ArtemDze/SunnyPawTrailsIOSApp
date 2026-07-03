//
//  OnboardingView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData
import PhotosUI

struct OnboardingView: View {
    @AppStorage(AppStorageKeys.hasOnboarded) private var hasOnboarded = false
    @Environment(\.modelContext) private var modelContext
    @State private var currentPage = 0

    @State private var dogName = ""
    @State private var selectedBreed: DogBreed = .mixed
    @State private var ageYears = 1
    @State private var skillLevel: SkillLevel = .beginner
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?

    private let pageCount = 4

    var body: some View {
        ZStack {
            PawBackground()

            VStack(spacing: 0) {
                headerBar

                TabView(selection: $currentPage) {
                    OnboardingWelcomePage().tag(0)
                    OnboardingClickerDemoPage().tag(1)
                    OnboardingProgressPage().tag(2)
                    OnboardingDogSetupPage(
                        dogName: $dogName,
                        selectedBreed: $selectedBreed,
                        ageYears: $ageYears,
                        skillLevel: $skillLevel,
                        selectedPhoto: $selectedPhoto,
                        photoData: $photoData
                    ).tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.42, dampingFraction: 0.82), value: currentPage)

                OnboardingPawIndicator(current: currentPage, total: pageCount)
                    .padding(.vertical, PawSpacing.md)

                bottomButton
            }
        }
    }

    private var headerBar: some View {
        VStack(spacing: PawSpacing.sm) {
            HStack {
                if currentPage > 0 {
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                            currentPage -= 1
                        }
                        HapticService.selection()
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title2)
                            .foregroundStyle(PawColors.tealDark)
                    }
                    .transition(.move(edge: .leading).combined(with: .opacity))
                }

                Spacer()

                if currentPage < pageCount - 1 {
                    Button(L10n.skip) { completeOnboarding() }
                        .font(PawTypography.callout)
                        .foregroundStyle(PawColors.tealDark)
                }
            }
            .padding(.horizontal, PawSpacing.md)
            .padding(.top, PawSpacing.xs)
            .animation(.spring(response: 0.35), value: currentPage)

            OnboardingProgressBar(current: currentPage, total: pageCount)
        }
    }

    @ViewBuilder
    private var bottomButton: some View {
        if currentPage < pageCount - 1 {
            PrimaryButton(
                title: currentPage == 2 ? "Almost there" : L10n.next,
                icon: "arrow.right"
            ) {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.75)) {
                    currentPage += 1
                }
                HapticService.selection()
            }
            .padding(.horizontal, PawSpacing.lg)
            .padding(.bottom, PawSpacing.lg)
        } else {
            PrimaryButton(title: L10n.getStarted, icon: "checkmark") {
                saveDogAndFinish()
            }
            .disabled(dogName.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(dogName.trimmingCharacters(in: .whitespaces).isEmpty ? 0.6 : 1)
            .padding(.horizontal, PawSpacing.lg)
            .padding(.bottom, PawSpacing.lg)
        }
    }

    private func saveDogAndFinish() {
        let trimmed = dogName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let dog = DogProfile(
            name: trimmed,
            breed: selectedBreed.displayName,
            ageYears: ageYears,
            skillLevel: skillLevel,
            photoData: photoData,
            isActive: true
        )
        modelContext.insert(dog)
        modelContext.setActiveDog(dog)
        try? modelContext.save()
        HapticService.success()
        completeOnboarding()
    }

    private func completeOnboarding() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            hasOnboarded = true
        }
    }
}

#Preview {
    OnboardingView()
        .modelContainer(for: [DogProfile.self, TrainingProgram.self], inMemory: true)
}
