//
//  HomeView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage(AppStorageKeys.weeklyGoalSessions) private var weeklyGoalSessions = 6
    @State private var viewModel = HomeViewModel()
    @State private var showTipsLibrary = false
    @State private var showClickerMode = false
    @State private var previewLesson: Lesson?

    let onStartSession: (Lesson) -> Void
    let onOpenTrainHub: () -> Void
    @Binding var selectedTab: Int

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: PawSpacing.lg) {
                        headerSection
                        if viewModel.isLoading {
                            SkeletonCard()
                            SkeletonLoader(height: 180, cornerRadius: PawRadius.xl)
                        } else {
                            quickActionsGrid.staggeredAppear(index: 0)
                            bentoStats.staggeredAppear(index: 1)
                            todaysTrainingCard.staggeredAppear(index: 2)
                            if !viewModel.weakCommandItems.isEmpty {
                                reviewSection.staggeredAppear(index: 3)
                            }
                            dailyTipSection.staggeredAppear(index: 4)
                            if let breedTip = viewModel.breedTip {
                                TipBannerCard(tip: breedTip).staggeredAppear(index: 5)
                            }
                            streakCard.staggeredAppear(index: 6)
                            recommendedSection.staggeredAppear(index: 7)
                        }
                    }
                    .padding(PawSpacing.md)
                    .padding(.bottom, PawSpacing.md)
                }
            }
            .navigationBarHidden(true)
            .onAppear { viewModel.load(context: modelContext, weeklyGoalSessions: weeklyGoalSessions) }
            .onChange(of: weeklyGoalSessions) { _, goal in
                viewModel.load(context: modelContext, weeklyGoalSessions: goal)
            }
            .onReceive(NotificationCenter.default.publisher(for: .statsDidUpdate)) { _ in
                viewModel.load(context: modelContext, weeklyGoalSessions: weeklyGoalSessions)
            }
            .sheet(isPresented: $showTipsLibrary) { TipsLibraryView() }
            .fullScreenCover(isPresented: $showClickerMode) { ClickerModeView() }
            .sheet(isPresented: Binding(
                get: { previewLesson != nil },
                set: { if !$0 { previewLesson = nil } }
            )) {
                if let lesson = previewLesson {
                    LessonPreviewSheet(lesson: lesson) {
                        previewLesson = nil
                        onStartSession(lesson)
                    }
                }
            }
        }
    }

    private var quickActionsGrid: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Explore", subtitle: "Everything in one place")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: PawSpacing.sm) {
                QuickActionTile(icon: "heart.fill", title: "Care", tint: PawColors.coral) {
                    selectedTab = 2
                }
                QuickActionTile(icon: "list.star", title: "Programs", tint: PawColors.violet) {
                    selectedTab = 1
                }
                QuickActionTile(icon: "chart.bar.fill", title: "Progress", tint: PawColors.teal) {
                    selectedTab = 3
                }
                QuickActionTile(icon: "books.vertical.fill", title: "Tips", tint: PawColors.amber) {
                    showTipsLibrary = true
                }
                QuickActionTile(icon: "hand.tap.fill", title: "Clicker", tint: PawColors.amberDark) {
                    showClickerMode = true
                }
                QuickActionTile(icon: "figure.walk", title: "Train", tint: PawColors.sage) {
                    onOpenTrainHub()
                }
            }
        }
    }

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.appName)
                    .font(PawTypography.title)
                    .foregroundStyle(PawColors.tealDark)
                Text(viewModel.greeting)
                    .font(PawTypography.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(L10n.appTagline)
                    .font(PawTypography.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if viewModel.activeDog?.photoData != nil {
                dogAvatar(size: 56)
                    .overlay(alignment: .bottomTrailing) {
                        StarCharmBadge(size: 18).offset(x: 4, y: 4)
                    }
            } else {
                MascotAvatar(size: 56)
            }
        }
        .padding(.top, PawSpacing.xs)
    }

    private var bentoStats: some View {
        HStack(spacing: PawSpacing.sm) {
            BentoStatTile(icon: "flame.fill", value: viewModel.streakText, label: "Day streak", tint: PawColors.coral)
            BentoStatTile(icon: "heart.fill", value: viewModel.careDoneToday, label: "Care today", tint: PawColors.sage)
            BentoStatTile(icon: "figure.walk", value: viewModel.weeklySessionsText, label: "Sessions", tint: PawColors.teal)
        }
    }

    private var todaysTrainingCard: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: L10n.todaysTraining, subtitle: "Optional — when you're ready")
            if let lesson = viewModel.todaysLesson {
                CardView(style: .glass) {
                    HStack(spacing: PawSpacing.sm) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(lesson.title).font(PawTypography.headline)
                            Label("\(lesson.estimatedMinutes) min · \(lesson.steps.count) steps", systemImage: "clock")
                                .font(PawTypography.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Preview") {
                            previewLesson = lesson
                        }
                        .font(PawTypography.micro)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(PawColors.teal.opacity(0.12), in: Capsule())
                        .foregroundStyle(PawColors.tealDark)
                        .buttonStyle(SpringButtonStyle())
                    }
                }
            } else {
                CardView {
                    Text("Browse Programs to unlock your first lesson.")
                        .font(PawTypography.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Needs Practice", subtitle: "Commands to revisit")
            ForEach(viewModel.weakCommandItems) { item in
                CardView(padding: PawSpacing.sm) {
                    HStack(spacing: PawSpacing.sm) {
                        Image(systemName: "arrow.counterclockwise.circle.fill")
                            .font(.title2).foregroundStyle(PawColors.coral)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.command.commandName).font(PawTypography.headline)
                            Text("Last practiced \(item.command.lastPracticed.formatted(date: .abbreviated, time: .omitted))")
                                .font(PawTypography.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let lesson = item.lesson {
                            Button("Preview") { previewLesson = lesson }
                                .font(PawTypography.micro)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(PawColors.coral.opacity(0.15), in: Capsule())
                                .foregroundStyle(PawColors.coral)
                                .buttonStyle(SpringButtonStyle())
                        }
                    }
                }
            }
        }
    }

    private var dailyTipSection: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Tip of the Day", subtitle: "In-app coaching")
            TipBannerCard(tip: viewModel.dailyTip) { showTipsLibrary = true }
        }
    }

    private var streakCard: some View {
        CardView {
            HStack(spacing: PawSpacing.md) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Training streak")
                        .font(PawTypography.headline)
                    Text("\(viewModel.streakDays) consecutive training \(viewModel.streakDays == 1 ? "day" : "days")")
                        .font(PawTypography.captionBold)
                        .foregroundStyle(PawColors.coral)
                    Text("Train on back-to-back days to reach a 7-day milestone.")
                        .font(PawTypography.caption).foregroundStyle(.secondary)
                }
                ProgressRing(
                    progress: viewModel.streakMilestoneProgress,
                    lineWidth: 7,
                    size: 78,
                    label: "Milestone",
                    subtitle: "\(min(viewModel.streakDays, 7))/7"
                )
            }
        }
    }

    private var recommendedSection: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: L10n.recommended, subtitle: "Tap to preview first", actionTitle: "Programs") { selectedTab = 1 }
            if viewModel.recommendedLessons.isEmpty {
                EmptyStateView(icon: "books.vertical", title: "No lessons yet", subtitle: "Explore programs to unlock training lessons.", actionTitle: "Browse Programs") { selectedTab = 1 }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: PawSpacing.sm) {
                        ForEach(Array(viewModel.recommendedLessons.enumerated()), id: \.element.id) { index, lesson in
                            RecommendedLessonCard(lesson: lesson, accentIndex: index) { previewLesson = lesson }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    @ViewBuilder
    private func dogAvatar(size: CGFloat) -> some View {
        if let data = viewModel.activeDog?.photoData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage).resizable().scaledToFill().frame(width: size, height: size).clipShape(Circle())
        } else {
            Circle().fill(PawColors.teal.opacity(0.2)).frame(width: size, height: size)
                .overlay { Image(systemName: "dog.fill").font(.title2).foregroundStyle(PawColors.tealDark) }
        }
    }
}

struct QuickActionTile: View {
    let icon: String
    let title: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 40, height: 40)
                    .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous))
                Text(title)
                    .font(PawTypography.micro)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PawSpacing.sm)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
        }
        .buttonStyle(SpringButtonStyle())
    }
}

struct RecommendedLessonCard: View {
    let lesson: Lesson
    var accentIndex: Int = 0
    let action: () -> Void

    private var accent: Color {
        [PawColors.teal, PawColors.amber, PawColors.violet, PawColors.sage][accentIndex % 4]
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: PawRadius.lg, style: .continuous)
                        .fill(LinearGradient(colors: [accent, accent.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 168, height: 100)
                    Image(systemName: "eye.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.white.opacity(0.35))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Text("\(lesson.estimatedMinutes) min")
                        .font(PawTypography.micro)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(10)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(lesson.title).font(PawTypography.captionBold).foregroundStyle(.primary).lineLimit(2)
                    Text("Tap to preview").font(PawTypography.caption).foregroundStyle(.secondary)
                }
                .padding(PawSpacing.sm)
                .frame(width: 168, alignment: .leading)
            }
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.lg, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: PawRadius.lg, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 0.5) }
            .shadow(color: accent.opacity(0.25), radius: 10, y: 5)
        }
        .buttonStyle(SpringButtonStyle())
    }
}