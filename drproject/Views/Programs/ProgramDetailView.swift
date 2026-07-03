//
//  ProgramDetailView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct ProgramDetailView: View {
    let program: TrainingProgram
    let onStartLesson: (Lesson) -> Void
    var viewModel: ProgramsViewModel?

    @State private var previewLesson: Lesson?

    private var sortedLessons: [Lesson] { program.lessons.sorted { $0.orderIndex < $1.orderIndex } }
    private var accent: Color { PawColors.categoryAccent(program.category) }

    private var completedCount: Int { viewModel?.completedCount(for: program) ?? 0 }
    private var progress: Double { viewModel?.progress(for: program) ?? 0 }

    var body: some View {
        ZStack {
            PawBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: PawSpacing.lg) {
                    HeroCard {
                        VStack(alignment: .leading, spacing: PawSpacing.sm) {
                            HStack {
                                Image(systemName: program.category.icon).font(.title2)
                                DifficultyBadge(difficulty: program.difficulty)
                            }.foregroundStyle(.white.opacity(0.92))
                            Text(program.title).font(PawTypography.title).foregroundStyle(.white)
                            Text(program.programDescription).font(PawTypography.body).foregroundStyle(.white.opacity(0.88))
                            Text("\(completedCount)/\(sortedLessons.count) lessons completed")
                                .font(PawTypography.micro).foregroundStyle(.white.opacity(0.75)).textCase(.uppercase)
                            if progress > 0 {
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(.white.opacity(0.2))
                                        Capsule().fill(.white)
                                            .frame(width: max(geo.size.width * progress, 8))
                                    }
                                }
                                .frame(height: 6)
                            }
                        }
                    }
                    SectionHeader(title: "Lessons", subtitle: "Preview first, train when ready")
                    ForEach(sortedLessons, id: \.id) { lesson in
                        LessonRow(
                            lesson: lesson,
                            accent: accent,
                            isCompleted: viewModel?.isLessonCompleted(lesson) ?? false
                        ) {
                            if lesson.isUnlocked { previewLesson = lesson }
                        }
                    }
                }
                .padding(PawSpacing.md)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: Binding(
            get: { previewLesson != nil },
            set: { if !$0 { previewLesson = nil } }
        )) {
            if let lesson = previewLesson {
                LessonPreviewSheet(lesson: lesson) {
                    previewLesson = nil
                    onStartLesson(lesson)
                }
            }
        }
    }
}

struct LessonRow: View {
    let lesson: Lesson
    var accent: Color = PawColors.teal
    var isCompleted: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CardView(padding: PawSpacing.sm, style: lesson.isUnlocked ? .glass : .solid) {
                HStack(spacing: PawSpacing.sm) {
                    ZStack {
                        RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous)
                            .fill(lesson.isUnlocked ? accent.opacity(0.18) : Color.secondary.opacity(0.08))
                            .frame(width: 56, height: 56)
                        if isCompleted {
                            Image(systemName: "checkmark.seal.fill").foregroundStyle(PawColors.sage)
                        } else {
                            Image(systemName: lesson.isUnlocked ? "list.bullet.rectangle.fill" : "lock.fill")
                                .foregroundStyle(lesson.isUnlocked ? accent : .secondary)
                        }
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(lesson.title).font(PawTypography.headline).foregroundStyle(lesson.isUnlocked ? .primary : .secondary)
                        Text(lesson.lessonDescription).font(PawTypography.caption).foregroundStyle(.secondary).lineLimit(1)
                        Label("\(lesson.estimatedMinutes) min · \(lesson.steps.count) steps", systemImage: "clock")
                            .font(PawTypography.micro).foregroundStyle(accent)
                    }
                    Spacer()
                    if lesson.isUnlocked {
                        Image(systemName: "eye.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(accent, in: Circle())
                    }
                }
            }
        }
        .buttonStyle(SpringButtonStyle())
        .disabled(!lesson.isUnlocked)
    }
}
