//
//  TrainView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData

struct TrainView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage(AppStorageKeys.clickerEnabled) private var clickerEnabled = true
    @AppStorage(AppStorageKeys.hapticsEnabled) private var hapticsEnabled = true
    @AppStorage(AppStorageKeys.weeklyGoalSessions) private var weeklyGoalSessions = 6
    @Bindable var viewModel: TrainViewModel
    @Binding var sessionLesson: Lesson?
    @Binding var isPresented: Bool
    @State private var profileVM = ProfileViewModel()
    @State private var programGroups: [(program: TrainingProgram, lessons: [Lesson])] = []
    @State private var quickStartLesson: Lesson?
    @State private var showClickerMode = false

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground()
                Group {
                    if viewModel.isSessionComplete {
                        SessionSummaryView(viewModel: viewModel) { note, mood in
                            saveAndReset(note: note, mood: mood)
                        }
                    } else if viewModel.isSessionActive, viewModel.currentStep != nil {
                        activeSessionView
                            .overlay {
                                if viewModel.isResting {
                                    restOverlay
                                }
                            }
                            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.isResting)
                    } else {
                        lessonPickerView
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                profileVM.load(context: modelContext)
                loadAvailableLessons()
            }
            .onChange(of: sessionLesson?.id) { _, _ in
                if let lesson = sessionLesson {
                    startLesson(lesson)
                    sessionLesson = nil
                }
            }
            .fullScreenCover(isPresented: $showClickerMode) {
                ClickerModeView()
            }
        }
    }

    // MARK: - Lesson Picker (all in-app)

    private var lessonPickerView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: PawSpacing.lg) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        AppBrandLabel(style: .inline)
                        Text("Train").font(PawTypography.display)
                        Text("Pick a lesson when you're ready")
                            .font(PawTypography.body).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        isPresented = false
                        HapticService.selection()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                }

                if let lesson = quickStartLesson {
                    quickStartCard(lesson)
                }

                toolsSection

                if programGroups.isEmpty {
                    CardView {
                        VStack(alignment: .leading, spacing: PawSpacing.sm) {
                            Label("No lessons unlocked yet", systemImage: "lock.open.fill")
                                .font(PawTypography.headline).foregroundStyle(PawColors.amberDark)
                            Text("Complete onboarding or finish a program lesson to unlock more training sessions.")
                                .font(PawTypography.caption).foregroundStyle(.secondary)
                        }
                    }
                } else {
                    ForEach(programGroups, id: \.program.id) { group in
                        programSection(group.program, lessons: group.lessons)
                    }
                }
            }
            .padding(PawSpacing.md)
            .padding(.bottom, PawSpacing.md)
        }
    }

    private var toolsSection: some View {
        HStack(spacing: PawSpacing.sm) {
            Button { showClickerMode = true; HapticService.impact(.light) } label: {
                CardView(padding: PawSpacing.sm, style: .glass) {
                    HStack(spacing: PawSpacing.sm) {
                        Image(systemName: "hand.tap.fill")
                            .font(.title2)
                            .foregroundStyle(PawColors.amberDark)
                            .frame(width: 44, height: 44)
                            .background(PawColors.amber.opacity(0.14), in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Clicker Mode").font(PawTypography.captionBold)
                            Text("Free practice").font(PawTypography.micro).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(SpringButtonStyle())

            CardView(padding: PawSpacing.sm, style: .glass) {
                VStack(alignment: .leading, spacing: 2) {
                    Label("Rest Timer", systemImage: "pause.circle.fill")
                        .font(PawTypography.captionBold)
                        .foregroundStyle(PawColors.tealDark)
                    Text("\(viewModel.restDuration)s between steps")
                        .font(PawTypography.micro)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var restOverlay: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            CardView(style: .glass) {
                VStack(spacing: PawSpacing.lg) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(PawColors.teal)
                        .symbolEffect(.pulse)
                    Text("Rest Break")
                        .font(PawTypography.title)
                    Text("Give your dog a treat and a moment to process")
                        .font(PawTypography.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    ZStack {
                        Circle().stroke(Color.secondary.opacity(0.12), lineWidth: 8).frame(width: 120, height: 120)
                        Circle()
                            .trim(from: 0, to: viewModel.restProgress)
                            .stroke(PawColors.teal, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .frame(width: 120, height: 120)
                            .animation(.linear(duration: 1), value: viewModel.restSecondsRemaining)
                        VStack(spacing: 2) {
                            Text("\(viewModel.restSecondsRemaining)")
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                                .monospacedDigit()
                                .contentTransition(.numericText())
                            Text("seconds")
                                .font(PawTypography.micro)
                                .foregroundStyle(.secondary)
                        }
                    }
                    PrimaryButton(title: "Skip Rest", icon: "forward.fill", style: .secondary) {
                        viewModel.skipRest()
                    }
                }
                .padding(PawSpacing.md)
            }
            .padding(PawSpacing.lg)
            .transition(.scale(scale: 0.9).combined(with: .opacity))
        }
    }

    private func quickStartCard(_ lesson: Lesson) -> some View {
        Button { startLesson(lesson) } label: {
            HeroCard {
                VStack(alignment: .leading, spacing: PawSpacing.sm) {
                    Label("Quick Start", systemImage: "bolt.fill")
                        .font(PawTypography.captionBold).foregroundStyle(.white.opacity(0.9))
                    Text(lesson.title).font(PawTypography.title).foregroundStyle(.white)
                    HStack {
                        Label("\(lesson.steps.count) guided steps", systemImage: "list.bullet.rectangle")
                        Label("\(lesson.estimatedMinutes) min", systemImage: "clock.fill")
                    }
                    .font(PawTypography.caption).foregroundStyle(.white.opacity(0.88))
                }
            }
        }
        .buttonStyle(SpringButtonStyle())
    }

    private func programSection(_ program: TrainingProgram, lessons: [Lesson]) -> some View {
        let accent = PawColors.categoryAccent(program.category)
        return VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: program.title, subtitle: program.category.displayName)
            ForEach(lessons, id: \.id) { lesson in
                Button { startLesson(lesson) } label: {
                    CardView(padding: PawSpacing.sm) {
                        HStack(spacing: PawSpacing.sm) {
                            ZStack {
                                RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous)
                                    .fill(accent.opacity(0.16)).frame(width: 52, height: 52)
                                Image(systemName: program.category.icon)
                                    .foregroundStyle(accent)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(lesson.title).font(PawTypography.headline).foregroundStyle(.primary)
                                Text(lesson.lessonDescription).font(PawTypography.caption).foregroundStyle(.secondary).lineLimit(2)
                                Label("\(lesson.steps.count) steps · \(lesson.estimatedMinutes) min", systemImage: "figure.walk")
                                    .font(PawTypography.micro).foregroundStyle(accent)
                            }
                            Spacer()
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.title3).foregroundStyle(accent)
                        }
                    }
                }
                .buttonStyle(SpringButtonStyle())
            }
        }
    }

    // MARK: - Active Session

    private var activeSessionView: some View {
        VStack(spacing: 0) {
            sessionHeader
            TabView(selection: $viewModel.currentStepIndex) {
                ForEach(Array(viewModel.sortedSteps.enumerated()), id: \.element.id) { index, step in
                    stepCard(step, index: index)
                        .tag(index)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.42, dampingFraction: 0.82), value: viewModel.currentStepIndex)
            sessionControls
        }
    }

    private var sessionHeader: some View {
        VStack(spacing: PawSpacing.sm) {
            HStack {
                Button {
                    viewModel.cancelSession()
                    loadAvailableLessons()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("End session")

                Spacer()

                VStack(spacing: 2) {
                    Text(viewModel.lesson?.title ?? "Session")
                        .font(PawTypography.captionBold).foregroundStyle(PawColors.tealDark).lineLimit(1)
                    Label(viewModel.formattedTime, systemImage: "timer")
                        .font(PawTypography.headline).monospacedDigit()
                }

                Spacer()

                Text("\(viewModel.currentStepIndex + 1)/\(viewModel.sortedSteps.count)")
                    .font(PawTypography.micro)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: Capsule())
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.12))
                    Capsule().fill(PawColors.brandGradient)
                        .frame(width: max(geo.size.width * viewModel.progress, 8))
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: viewModel.progress)
                }
            }
            .frame(height: 8)
        }
        .padding(PawSpacing.md)
    }

    private func stepCard(_ step: TrainingStep, index: Int) -> some View {
        CardView(style: .glass) {
            VStack(spacing: PawSpacing.lg) {
                ZStack {
                    Circle().fill(PawColors.amber.opacity(0.15)).frame(width: 88, height: 88)
                    Text("\(index + 1)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(PawColors.brandGradient)
                }
                Text(step.title).font(PawTypography.title).multilineTextAlignment(.center)
                Text(step.instruction)
                    .font(PawTypography.body).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center).lineSpacing(4)
                HStack(spacing: PawSpacing.sm) {
                    Label("Target: \(step.targetReps) reps", systemImage: "repeat")
                    Label("In-app guide", systemImage: "text.book.closed.fill")
                }
                .font(PawTypography.captionBold).foregroundStyle(PawColors.tealDark)
                .padding(.horizontal, PawSpacing.sm).padding(.vertical, PawSpacing.xxs)
                .background(PawColors.teal.opacity(0.12), in: Capsule())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PawSpacing.lg)
        }
        .padding(.horizontal, PawSpacing.md)
    }

    private var sessionControls: some View {
        VStack(spacing: PawSpacing.sm) {
            repCounter
            HStack(spacing: PawSpacing.sm) {
                PrimaryButton(title: L10n.markMastered, icon: "checkmark.circle.fill") {
                    viewModel.markStep(.mastered, clickerEnabled: clickerEnabled, hapticsEnabled: hapticsEnabled)
                }
                .disabled(viewModel.isResting)
                PrimaryButton(title: L10n.needsPractice, icon: "arrow.counterclockwise", style: .secondary) {
                    viewModel.markStep(.needsPractice, clickerEnabled: clickerEnabled, hapticsEnabled: hapticsEnabled)
                }
                .disabled(viewModel.isResting)
            }
            Button {
                viewModel.incrementRep(clickerEnabled: clickerEnabled, hapticsEnabled: hapticsEnabled)
            } label: {
                HStack(spacing: PawSpacing.sm) {
                    Image(systemName: "hand.tap.fill")
                    Text("Clicker")
                    Text("·")
                    Text("\(viewModel.repCount)/\(viewModel.currentStep?.targetReps ?? 0) reps").monospacedDigit()
                }
                .font(PawTypography.callout.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(PawColors.amber.opacity(0.14), in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
                .foregroundStyle(PawColors.amberDark)
            }
            .buttonStyle(SpringButtonStyle())
            .padding(.bottom, PawSpacing.sm)
        }
        .padding(.horizontal, PawSpacing.md)
        .padding(.top, PawSpacing.xs)
        .background(.ultraThinMaterial)
    }

    private var repCounter: some View {
        HStack {
            Button {
                if viewModel.currentStepIndex > 0 { viewModel.goToPreviousStep(); HapticService.selection() }
            } label: {
                Image(systemName: "chevron.left.circle.fill").font(.title2)
                    .foregroundStyle(viewModel.currentStepIndex > 0 ? PawColors.tealDark : .secondary.opacity(0.3))
            }.disabled(viewModel.currentStepIndex == 0)
            Spacer()
            VStack(spacing: 2) {
                Text("\(viewModel.repCount)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                    .bounceOnChange(viewModel.repCount)
                Text("reps").font(PawTypography.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                viewModel.incrementRep(clickerEnabled: clickerEnabled, hapticsEnabled: hapticsEnabled)
            } label: {
                Image(systemName: "plus.circle.fill").font(.title2).foregroundStyle(PawColors.amberDark)
            }
        }
        .padding(.horizontal, PawSpacing.lg)
    }

    // MARK: - Actions

    private func startLesson(_ lesson: Lesson) {
        viewModel.startSession(with: lesson)
        HapticService.impact(.medium)
    }

    private func loadAvailableLessons() {
        let descriptor = FetchDescriptor<TrainingProgram>(sortBy: [SortDescriptor(\.sortOrder)])
        let programs = (try? modelContext.fetch(descriptor)) ?? []
        programGroups = programs.compactMap { program in
            let unlocked = program.lessons.filter(\.isUnlocked).sorted { $0.orderIndex < $1.orderIndex }
            guard !unlocked.isEmpty else { return nil }
            return (program, unlocked)
        }
        quickStartLesson = programGroups.flatMap(\.lessons).first
    }

    private func saveAndReset(note: String = "", mood: SessionMood? = nil) {
        viewModel.saveSession(
            context: modelContext,
            dog: profileVM.activeDog,
            noteText: note,
            mood: mood,
            weeklyGoalSessions: weeklyGoalSessions
        )
        sessionLesson = nil
        viewModel.reset()
        loadAvailableLessons()
        isPresented = false
    }
}
