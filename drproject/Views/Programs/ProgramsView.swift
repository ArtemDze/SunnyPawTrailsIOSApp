//
//  ProgramsView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData

struct ProgramsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = ProgramsViewModel()
    let onStartLesson: (Lesson) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: PawSpacing.lg) {
                        ScreenHeader(
                            title: "Programs",
                            subtitle: "Structured tracks for every skill level"
                        )
                        categoryFilter
                        if viewModel.isLoading {
                            ForEach(0..<3, id: \.self) { _ in SkeletonCard() }
                        } else if viewModel.filteredPrograms.isEmpty {
                            EmptyStateView(icon: "list.star", title: "No programs found", subtitle: "Try selecting a different category.")
                        } else {
                            ForEach(Array(viewModel.filteredPrograms.enumerated()), id: \.element.id) { index, program in
                                NavigationLink {
                                    ProgramDetailView(program: program, onStartLesson: onStartLesson, viewModel: viewModel)
                                } label: {
                                    ProgramCard(
                                        program: program,
                                        lessonCount: viewModel.lessons(for: program).count,
                                        completedCount: viewModel.completedCount(for: program),
                                        progress: viewModel.progress(for: program)
                                    )
                                }
                                .buttonStyle(.plain)
                                .staggeredAppear(index: index)
                            }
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

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PawSpacing.xs) {
                PillChip(title: "All", isSelected: viewModel.selectedCategory == nil) {
                    withAnimation(.spring(response: 0.3)) { viewModel.selectedCategory = nil }
                }
                ForEach(ProgramCategory.allCases) { category in
                    PillChip(title: category.displayName, isSelected: viewModel.selectedCategory == category, icon: category.icon) {
                        withAnimation(.spring(response: 0.3)) { viewModel.selectedCategory = category }
                    }
                }
            }
        }
    }
}

struct ProgramCard: View {
    let program: TrainingProgram
    let lessonCount: Int
    var completedCount: Int = 0
    var progress: Double = 0

    private var accent: Color { PawColors.categoryAccent(program.category) }

    var body: some View {
        CardView(style: .glass) {
            VStack(spacing: PawSpacing.sm) {
                HStack(spacing: PawSpacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous)
                            .fill(LinearGradient(colors: [accent, accent.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 62, height: 62)
                        Image(systemName: program.category.icon)
                            .font(.title2).foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(program.title).font(PawTypography.headline).foregroundStyle(.primary)
                            Spacer()
                            DifficultyBadge(difficulty: program.difficulty)
                        }
                        Text(program.programDescription).font(PawTypography.caption).foregroundStyle(.secondary).lineLimit(2)
                        HStack(spacing: 6) {
                            Label("\(completedCount)/\(lessonCount) done", systemImage: "checkmark.circle")
                            Text("·")
                            Text(program.category.displayName)
                        }
                        .font(PawTypography.micro).foregroundStyle(accent)
                    }
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 28, height: 28)
                        .background(.ultraThinMaterial, in: Circle())
                }
                if progress > 0 {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.secondary.opacity(0.12))
                            Capsule().fill(accent)
                                .frame(width: max(geo.size.width * progress, 8))
                                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
                        }
                    }
                    .frame(height: 6)
                }
            }
        }
    }
}

struct DifficultyBadge: View {
    let difficulty: Difficulty
    var body: some View {
        Text(difficulty.displayName)
            .font(PawTypography.micro)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(PawColors.difficultyColor(for: difficulty).opacity(0.15))
            .foregroundStyle(PawColors.difficultyColor(for: difficulty))
            .clipShape(Capsule())
    }
}
