//
//  LessonPreviewSheet.swift
//  Sunny Paw Trails
//

import SwiftUI

struct LessonPreviewSheet: View {
    let lesson: Lesson
    var onStartTraining: (() -> Void)?
    @Environment(\.dismiss) private var dismiss

    private var sortedSteps: [TrainingStep] {
        lesson.steps.sorted { $0.orderIndex < $1.orderIndex }
    }

    private var accent: Color {
        PawColors.categoryAccent(lesson.program?.category ?? .basicObedience)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: PawSpacing.lg) {
                        HeroCard {
                            VStack(alignment: .leading, spacing: PawSpacing.sm) {
                                if let program = lesson.program {
                                    Label(program.title, systemImage: program.category.icon)
                                        .font(PawTypography.captionBold)
                                        .foregroundStyle(.white.opacity(0.9))
                                }
                                Text(lesson.title)
                                    .font(PawTypography.title)
                                    .foregroundStyle(.white)
                                Text(lesson.lessonDescription)
                                    .font(PawTypography.body)
                                    .foregroundStyle(.white.opacity(0.88))
                                HStack {
                                    Label("\(lesson.estimatedMinutes) min", systemImage: "clock.fill")
                                    Label("\(sortedSteps.count) steps", systemImage: "list.bullet")
                                }
                                .font(PawTypography.caption)
                                .foregroundStyle(.white.opacity(0.85))
                            }
                        }

                        SectionHeader(title: "What You'll Learn", subtitle: "Preview before training")

                        ForEach(Array(sortedSteps.enumerated()), id: \.element.id) { index, step in
                            CardView(padding: PawSpacing.sm) {
                                HStack(alignment: .top, spacing: PawSpacing.sm) {
                                    Text("\(index + 1)")
                                        .font(PawTypography.captionBold)
                                        .foregroundStyle(.white)
                                        .frame(width: 28, height: 28)
                                        .background(accent, in: Circle())
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(step.title).font(PawTypography.headline)
                                        Text(step.instruction)
                                            .font(PawTypography.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(3)
                                        Label("\(step.targetReps) target reps", systemImage: "repeat")
                                            .font(PawTypography.micro)
                                            .foregroundStyle(accent)
                                    }
                                }
                            }
                        }

                        if let onStartTraining {
                            PrimaryButton(title: "Start Training Session", icon: "figure.walk", action: onStartTraining)
                        }

                        Button("Close") { dismiss() }
                            .font(PawTypography.callout)
                            .foregroundStyle(PawColors.tealDark)
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, PawSpacing.md)
                    }
                    .padding(PawSpacing.md)
                }
            }
            .navigationTitle("Lesson Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
