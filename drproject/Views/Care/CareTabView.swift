//
//  CareTabView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData

struct CareTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = CareViewModel()
    @State private var selectedTask: CareTaskType?

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground(style: .calm)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: PawSpacing.lg) {
                        headerSection
                        if viewModel.isLoading {
                            SkeletonCard()
                        } else {
                            progressCard.staggeredAppear(index: 0)
                            tasksGrid.staggeredAppear(index: 1)
                            if let task = selectedTask {
                                taskTipCard(task).transition(.move(edge: .top).combined(with: .opacity))
                            }
                            recentActivity.staggeredAppear(index: 2)
                        }
                    }
                    .padding(PawSpacing.md)
                }
            }
            .navigationBarHidden(true)
            .onAppear { viewModel.load(context: modelContext) }
            .onReceive(NotificationCenter.default.publisher(for: .statsDidUpdate)) { _ in
                viewModel.load(context: modelContext)
            }
        }
    }

    private var headerSection: some View {
            ScreenHeader(
                title: "Daily Care",
                subtitle: "Track walks, meals, play & wellness — not just training"
            )
    }

    private var progressCard: some View {
        CardView {
            HStack(spacing: PawSpacing.lg) {
                ProgressRing(
                    progress: viewModel.todayProgress,
                    lineWidth: 9,
                    size: 96,
                    label: "Today",
                    subtitle: "\(viewModel.completedCountToday())/\(CareTaskType.allCases.count)"
                )
                VStack(alignment: .leading, spacing: PawSpacing.sm) {
                    if let name = viewModel.activeDog?.name {
                        Text("\(name)'s Care")
                            .font(PawTypography.headline)
                    }
                    Label("\(viewModel.careStreak) day care streak", systemImage: "heart.fill")
                        .font(PawTypography.caption)
                        .foregroundStyle(PawColors.coral)
                    Text("Complete \(CareConstants.streakMinimumTasks)+ care tasks daily to build your streak.")
                        .font(PawTypography.micro)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var tasksGrid: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Today's Checklist", subtitle: "Tap to mark done")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PawSpacing.sm) {
                ForEach(CareTaskType.allCases) { task in
                    CareTaskCard(
                        task: task,
                        isCompleted: viewModel.isCompleted(task)
                    ) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            viewModel.toggleTask(task, context: modelContext)
                            selectedTask = task
                            HapticService.selection()
                            if viewModel.isCompleted(task) { HapticService.success() }
                        }
                    }
                }
            }
        }
    }

    private func taskTipCard(_ task: CareTaskType) -> some View {
        CardView(padding: PawSpacing.sm, style: .glass) {
            HStack(alignment: .top, spacing: PawSpacing.sm) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(PawColors.amber)
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title).font(PawTypography.captionBold)
                    Text(task.tip).font(PawTypography.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: PawSpacing.sm) {
            SectionHeader(title: "Recent Activity")
            if viewModel.recentLogs.isEmpty {
                CardView {
                    HStack(spacing: PawSpacing.sm) {
                        Image(systemName: "heart.text.square.fill")
                            .font(.title2)
                            .foregroundStyle(PawColors.sage)
                        Text("Mark care tasks above to start tracking your dog's daily routine.")
                            .font(PawTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                ForEach(viewModel.recentLogs, id: \.id) { log in
                    HStack(spacing: PawSpacing.sm) {
                        Image(systemName: log.taskType.icon)
                            .foregroundStyle(taskColor(log.taskType))
                            .frame(width: 32, height: 32)
                            .background(taskColor(log.taskType).opacity(0.14), in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(log.taskType.title).font(PawTypography.captionBold)
                            Text(log.completedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(PawTypography.micro)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(PawColors.sage)
                    }
                    .padding(PawSpacing.sm)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
                }
            }
        }
    }

    private func taskColor(_ task: CareTaskType) -> Color {
        switch task {
        case .morningWalk: return PawColors.teal
        case .feeding: return PawColors.amber
        case .freshWater: return PawColors.violet
        case .playTime: return PawColors.coral
        case .grooming: return PawColors.sage
        case .restTime: return PawColors.violet
        }
    }
}

struct CareTaskCard: View {
    let task: CareTaskType
    let isCompleted: Bool
    let action: () -> Void

    private var tint: Color {
        switch task {
        case .morningWalk: return PawColors.teal
        case .feeding: return PawColors.amber
        case .freshWater: return PawColors.violet
        case .playTime: return PawColors.coral
        case .grooming: return PawColors.sage
        case .restTime: return PawColors.violet
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: PawSpacing.xs) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: task.icon)
                        .font(.title2)
                        .foregroundStyle(isCompleted ? .white : tint)
                        .frame(width: 48, height: 48)
                        .background(isCompleted ? tint : tint.opacity(0.14), in: Circle())
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.white)
                            .background(Circle().fill(tint).padding(-2))
                            .offset(x: 4, y: -4)
                    }
                }
                Text(task.title)
                    .font(PawTypography.micro)
                    .foregroundStyle(isCompleted ? tint : .primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(PawSpacing.sm)
            .background(isCompleted ? tint.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous)
                    .strokeBorder(isCompleted ? tint.opacity(0.35) : Color.secondary.opacity(0.12), lineWidth: 1)
            }
        }
        .buttonStyle(SpringButtonStyle())
    }
}
