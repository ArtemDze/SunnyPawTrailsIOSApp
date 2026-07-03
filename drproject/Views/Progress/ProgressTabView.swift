//
//  ProgressTabView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData
import Charts

struct ProgressTabView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage(AppStorageKeys.weeklyGoalSessions) private var weeklyGoalSessions = 6
    @State private var viewModel = ProgressViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: PawSpacing.lg) {
                        ScreenHeader(
                            title: "Progress",
                            subtitle: "Your training journey at a glance"
                        )
                        if viewModel.isLoading {
                            SkeletonCard(); SkeletonLoader(height: 200, cornerRadius: PawRadius.lg)
                        } else {
                            weeklyGoalSection.staggeredAppear(index: 0)
                            sessionsChart.staggeredAppear(index: 1)
                            recentSessionsSection.staggeredAppear(index: 2)
                            journalSection.staggeredAppear(index: 3)
                            masteryBreakdownChart.staggeredAppear(index: 4)
                            masteryGrid.staggeredAppear(index: 5)
                        }
                    }
                    .padding(PawSpacing.md)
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
        }
    }

    private var weeklyGoalSection: some View {
        CardView {
            VStack(spacing: PawSpacing.md) {
                HStack(spacing: PawSpacing.lg) {
                    ProgressRing(
                        progress: viewModel.weeklyProgress,
                        lineWidth: 10,
                        size: 108,
                        label: L10n.weeklyGoal,
                        subtitle: "\(viewModel.weeklySessionCount)/\(viewModel.weeklyGoal)"
                    )
                    VStack(spacing: PawSpacing.sm) {
                        BentoStatTile(icon: "figure.walk", value: "\(viewModel.totalSessions)", label: "Sessions", tint: PawColors.teal)
                        BentoStatTile(icon: "clock.fill", value: "\(viewModel.totalMinutes)m", label: "Total time", tint: PawColors.amber)
                    }
                }
                HStack(spacing: PawSpacing.sm) {
                    BentoStatTile(icon: "repeat", value: "\(viewModel.totalReps)", label: "Total reps", tint: PawColors.violet)
                    BentoStatTile(icon: "checkmark.seal.fill", value: "\(viewModel.totalMasteredSteps)", label: "Mastered", tint: PawColors.sage)
                    BentoStatTile(icon: "arrow.counterclockwise", value: "\(viewModel.totalNeedsPracticeSteps)", label: "Review", tint: PawColors.coral)
                }
            }
        }
    }

    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Recent Sessions", subtitle: "Last 10 training sessions")
            if viewModel.recentSessions.isEmpty {
                CardView {
                    Text(L10n.noSessionsSubtitle)
                        .font(PawTypography.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                ForEach(viewModel.recentSessions, id: \.id) { session in
                    SessionStatCard(session: session)
                }
            }
        }
    }

    private var journalSection: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Training Journal", subtitle: "Notes from your sessions")
            if viewModel.journalEntries.isEmpty {
                CardView {
                    HStack(spacing: PawSpacing.sm) {
                        Image(systemName: "book.closed.fill")
                            .font(.title2)
                            .foregroundStyle(PawColors.violet)
                        Text("Complete a session and add a note to start your journal.")
                            .font(PawTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                ForEach(viewModel.journalEntries.prefix(5), id: \.id) { entry in
                    JournalEntryCard(entry: entry)
                }
            }
        }
    }

    private var sessionsChart: some View {
        CardView {
            VStack(alignment: .leading, spacing: PawSpacing.sm) {
                SectionHeader(title: "Training Minutes", subtitle: "Last 14 days")
                if viewModel.chartData.allSatisfy({ $0.count == 0 }) {
                    Text(L10n.noSessionsSubtitle).font(PawTypography.caption).foregroundStyle(.secondary).frame(height: 160).frame(maxWidth: .infinity)
                } else {
                    Chart(viewModel.chartData) { point in
                        BarMark(x: .value("Date", point.date, unit: .day), y: .value("Minutes", point.minutes))
                            .foregroundStyle(PawColors.heroGradient)
                            .cornerRadius(6)
                            .annotation(position: .top, spacing: 2) {
                                if point.count > 0 {
                                    Text("\(point.count)")
                                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.secondary)
                                }
                            }
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 3)) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                        }
                    }
                    .frame(height: 180)
                }
            }
        }
    }

    private var masteryBreakdownChart: some View {
        CardView {
            VStack(alignment: .leading, spacing: PawSpacing.sm) {
                SectionHeader(title: "Mastery Breakdown")
                if viewModel.masteries.isEmpty {
                    Text("Complete sessions to track command mastery.").font(PawTypography.caption).foregroundStyle(.secondary)
                } else {
                    Chart(viewModel.masteryBreakdown) { item in
                        SectorMark(angle: .value("Count", max(item.count, 0)), innerRadius: .ratio(0.58), angularInset: 2.5)
                            .foregroundStyle(PawColors.masteryColor(for: item.level))
                    }
                    .frame(height: 170)
                    HStack(spacing: PawSpacing.md) {
                        ForEach(viewModel.masteryBreakdown) { item in
                            HStack(spacing: 4) {
                                Circle().fill(PawColors.masteryColor(for: item.level)).frame(width: 8, height: 8)
                                Text("\(item.level.displayName) (\(item.count))").font(PawTypography.caption)
                            }
                        }
                    }
                }
            }
        }
    }

    private var masteryGrid: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Command Mastery")
            if viewModel.masteries.isEmpty {
                EmptyStateView(icon: "square.grid.3x3", title: L10n.noSessions, subtitle: L10n.noSessionsSubtitle)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PawSpacing.sm) {
                    ForEach(viewModel.masteries, id: \.id) { mastery in
                        MasteryGridCell(mastery: mastery)
                    }
                }
            }
        }
    }
}

struct JournalEntryCard: View {
    let entry: SessionRecord

    private var moodTint: Color {
        guard let mood = entry.mood else { return PawColors.teal }
        switch mood {
        case .great: return PawColors.sage
        case .good: return PawColors.teal
        case .okay: return PawColors.amber
        case .tough: return PawColors.coral
        }
    }

    var body: some View {
        CardView(padding: PawSpacing.sm, style: .glass) {
            VStack(alignment: .leading, spacing: PawSpacing.xs) {
                HStack {
                    if let mood = entry.mood {
                        Label(mood.displayName, systemImage: mood.icon)
                            .font(PawTypography.micro)
                            .foregroundStyle(moodTint)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(moodTint.opacity(0.12), in: Capsule())
                    }
                    Spacer()
                    Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                        .font(PawTypography.micro)
                        .foregroundStyle(.secondary)
                }
                Text(entry.lessonTitle)
                    .font(PawTypography.headline)
                Text(entry.programTitle)
                    .font(PawTypography.caption)
                    .foregroundStyle(.secondary)
                if !entry.noteText.isEmpty {
                    Text(entry.noteText)
                        .font(PawTypography.body)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
                HStack(spacing: PawSpacing.sm) {
                    Label("\(entry.durationSeconds / 60)m", systemImage: "clock")
                    Label("\(entry.repsCompleted) reps", systemImage: "repeat")
                    Label("\(entry.masteredCount) mastered", systemImage: "checkmark.seal")
                }
                .font(PawTypography.micro)
                .foregroundStyle(.secondary)
            }
        }
    }
}

struct SessionStatCard: View {
    let session: SessionRecord

    var body: some View {
        CardView(padding: PawSpacing.sm, style: .glass) {
            VStack(alignment: .leading, spacing: PawSpacing.xs) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(session.lessonTitle)
                            .font(PawTypography.headline)
                        Text(session.programTitle)
                            .font(PawTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(session.date.formatted(date: .abbreviated, time: .shortened))
                        .font(PawTypography.micro)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: PawSpacing.sm) {
                    statPill("\(session.durationSeconds / 60)m", "clock.fill", PawColors.teal)
                    statPill("\(session.repsCompleted) reps", "repeat", PawColors.violet)
                    statPill("\(session.masteredCount)", "checkmark.seal.fill", PawColors.sage)
                    if session.needsPracticeCount > 0 {
                        statPill("\(session.needsPracticeCount)", "arrow.counterclockwise", PawColors.coral)
                    }
                }
                if let mood = session.mood {
                    Label(mood.displayName, systemImage: mood.icon)
                        .font(PawTypography.micro)
                        .foregroundStyle(PawColors.tealDark)
                }
                if !session.noteText.isEmpty {
                    Text(session.noteText)
                        .font(PawTypography.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
    }

    private func statPill(_ text: String, _ icon: String, _ tint: Color) -> some View {
        Label(text, systemImage: icon)
            .font(PawTypography.micro)
            .foregroundStyle(tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tint.opacity(0.1), in: Capsule())
    }
}

struct MasteryGridCell: View {
    let mastery: CommandMasteryRecord
    private var tint: Color { PawColors.masteryColor(for: mastery.masteryLevel) }

    var body: some View {
        VStack(spacing: PawSpacing.xs) {
            Image(systemName: iconForLevel).font(.title2).foregroundStyle(tint)
                .frame(width: 44, height: 44)
                .background(tint.opacity(0.14), in: Circle())
            Text(mastery.commandName).font(PawTypography.captionBold).lineLimit(1)
            Text(mastery.masteryLevel.displayName).font(PawTypography.micro).foregroundStyle(.secondary).textCase(.uppercase)
            Text(mastery.lastPracticed.formatted(date: .abbreviated, time: .omitted))
                .font(PawTypography.micro)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(PawSpacing.sm)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous).strokeBorder(tint.opacity(0.25), lineWidth: 1) }
    }

    private var iconForLevel: String {
        switch mastery.masteryLevel {
        case .mastered: return "checkmark.seal.fill"
        case .learning: return "book.fill"
        case .needsPractice: return "arrow.counterclockwise"
        }
    }
}
