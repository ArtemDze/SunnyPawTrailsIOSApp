//
//  SessionSummaryView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct SessionSummaryView: View {
    let viewModel: TrainViewModel
    let onDone: (String, SessionMood?) -> Void

    @State private var noteText = ""
    @State private var selectedMood: SessionMood?
    @State private var showStats = false
    @State private var showJournal = false

    private var masteredCount: Int { viewModel.stepResults.values.filter { $0 == .mastered }.count }
    private var needsPracticeCount: Int { viewModel.stepResults.values.filter { $0 == .needsPractice }.count }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: PawSpacing.lg) {
                    Spacer(minLength: PawSpacing.xl)
                    SuccessBurstView()
                    Text(L10n.sessionComplete)
                        .font(PawTypography.display)
                        .staggeredAppear(index: 1)
                    Text(viewModel.lesson?.title ?? "Training Session")
                        .font(PawTypography.body)
                        .foregroundStyle(.secondary)
                        .staggeredAppear(index: 2)
                    if showStats {
                        HStack(spacing: PawSpacing.sm) {
                            summaryTile(viewModel.formattedTime, "Duration", "timer", PawColors.teal)
                                .staggeredAppear(index: 3)
                            summaryTile("\(viewModel.stepResults.count)", "Steps", "list.bullet", PawColors.amber)
                                .staggeredAppear(index: 4)
                            summaryTile("\(masteredCount)", "Mastered", "checkmark.seal.fill", PawColors.sage)
                                .staggeredAppear(index: 5)
                        }
                        HStack(spacing: PawSpacing.sm) {
                            summaryTile("\(viewModel.totalRepsCompleted)", "Reps", "repeat", PawColors.violet)
                                .staggeredAppear(index: 6)
                            summaryTile("\(needsPracticeCount)", "Review", "arrow.counterclockwise", PawColors.coral)
                                .staggeredAppear(index: 7)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    if showJournal {
                        journalSection
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    if showJournal {
                        PrimaryButton(title: "Save & Done", icon: "checkmark") {
                            onDone(noteText, selectedMood)
                        }
                        .padding(.horizontal, PawSpacing.lg)
                        .staggeredAppear(index: 7)
                    }
                }
                .padding(PawSpacing.md)
            }
            ConfettiView(isActive: true)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.5)) {
                showStats = true
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.85)) {
                showJournal = true
            }
        }
    }

    private var journalSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: PawSpacing.md) {
                Label("Session Journal", systemImage: "book.closed.fill")
                    .font(PawTypography.headline)
                    .foregroundStyle(PawColors.tealDark)
                Text("How did it go?")
                    .font(PawTypography.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: PawSpacing.sm) {
                    ForEach(SessionMood.allCases) { mood in
                        moodButton(mood)
                    }
                }
                TextField("Add a note (optional)", text: $noteText, axis: .vertical)
                    .font(PawTypography.body)
                    .lineLimit(3...5)
                    .padding(PawSpacing.sm)
                    .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous))
            }
        }
        .padding(.horizontal, PawSpacing.sm)
    }

    private func moodButton(_ mood: SessionMood) -> some View {
        let isSelected = selectedMood == mood
        let tint = moodColor(mood)
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                selectedMood = isSelected ? nil : mood
            }
            HapticService.selection()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: mood.icon)
                    .font(.title3)
                    .symbolEffect(.bounce, value: isSelected)
                Text(mood.displayName)
                    .font(PawTypography.micro)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PawSpacing.xs)
            .foregroundStyle(isSelected ? .white : tint)
            .background(isSelected ? tint : tint.opacity(0.12), in: RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous)
                    .strokeBorder(tint.opacity(isSelected ? 0 : 0.3), lineWidth: 1)
            }
            .scaleEffect(isSelected ? 1.05 : 1.0)
        }
        .buttonStyle(SpringButtonStyle())
    }

    private func moodColor(_ mood: SessionMood) -> Color {
        switch mood {
        case .great: return PawColors.sage
        case .good: return PawColors.teal
        case .okay: return PawColors.amber
        case .tough: return PawColors.coral
        }
    }

    private func summaryTile(_ value: String, _ label: String, _ icon: String, _ tint: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(tint)
            Text(value).font(PawTypography.headline)
            Text(label).font(PawTypography.micro).foregroundStyle(.secondary).textCase(.uppercase)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PawSpacing.sm)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous).strokeBorder(.white.opacity(0.3), lineWidth: 0.5) }
    }
}
