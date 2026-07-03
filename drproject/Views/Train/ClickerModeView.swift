//
//  ClickerModeView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct ClickerModeView: View {
    @AppStorage(AppStorageKeys.clickerEnabled) private var clickerEnabled = true
    @AppStorage(AppStorageKeys.hapticsEnabled) private var hapticsEnabled = true
    @Environment(\.dismiss) private var dismiss

    @State private var repCount = 0
    @State private var targetReps = 10
    @State private var elapsedSeconds = 0
    @State private var timerTask: Task<Void, Never>?
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            PawBackground()
            VStack(spacing: PawSpacing.lg) {
                header
                Spacer()
                clickerButton
                Spacer()
                statsRow
                targetStepper
            }
            .padding(PawSpacing.md)
        }
        .onAppear { startTimer() }
        .onDisappear { stopTimer() }
    }

    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(spacing: 2) {
                Text("Clicker Mode").font(PawTypography.headline)
                Text("Free practice").font(PawTypography.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { repCount = 0; HapticService.warning() } label: {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.title2)
                    .foregroundStyle(PawColors.coral)
            }
        }
        .padding(.top, PawSpacing.sm)
    }

    private var clickerButton: some View {
        Button {
            repCount += 1
            if hapticsEnabled { HapticService.impact(.medium) }
            if clickerEnabled { AudioService.shared.playClicker() }
            withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) { pulseScale = 1.08 }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6).delay(0.1)) { pulseScale = 1.0 }
            if repCount >= targetReps {
                if hapticsEnabled { HapticService.success() }
                if clickerEnabled { AudioService.shared.playSuccessCue() }
            }
        } label: {
            ZStack {
                Circle()
                    .fill(PawColors.heroGradient)
                    .frame(width: 220, height: 220)
                    .shadow(color: PawColors.amber.opacity(0.4), radius: 24, y: 10)
                Circle()
                    .strokeBorder(.white.opacity(0.35), lineWidth: 3)
                    .frame(width: 220, height: 220)
                VStack(spacing: 8) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.white)
                    Text("\(repCount)")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                    Text("TAP")
                        .font(PawTypography.micro)
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .scaleEffect(pulseScale)
            .gentlePulse(isActive: repCount < targetReps)
        }
        .buttonStyle(.plain)
    }

    private var statsRow: some View {
        HStack(spacing: PawSpacing.sm) {
            statTile("\(repCount)/\(targetReps)", "Reps", "repeat", PawColors.amber)
            statTile(formattedTime, "Time", "timer", PawColors.teal)
            statTile(repCount >= targetReps ? "Done!" : "\(max(targetReps - repCount, 0))", "To goal", "target", PawColors.sage)
        }
    }

    private var targetStepper: some View {
        CardView {
            HStack {
                Text("Target reps").font(PawTypography.headline)
                Spacer()
                HStack(spacing: PawSpacing.md) {
                    Button {
                        if targetReps > 5 { targetReps -= 5 }
                        HapticService.selection()
                    } label: {
                        Image(systemName: "minus.circle.fill").font(.title2).foregroundStyle(PawColors.tealDark)
                    }
                    Text("\(targetReps)").font(PawTypography.title).monospacedDigit().frame(width: 40)
                    Button {
                        if targetReps < 50 { targetReps += 5 }
                        HapticService.selection()
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title2).foregroundStyle(PawColors.amberDark)
                    }
                }
            }
        }
    }

    private func statTile(_ value: String, _ label: String, _ icon: String, _ tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(tint)
            Text(value).font(PawTypography.headline).monospacedDigit()
            Text(label).font(PawTypography.micro).foregroundStyle(.secondary).textCase(.uppercase)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PawSpacing.sm)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
    }

    private var formattedTime: String {
        String(format: "%02d:%02d", elapsedSeconds / 60, elapsedSeconds % 60)
    }

    private func startTimer() {
        timerTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                if !Task.isCancelled { elapsedSeconds += 1 }
            }
        }
    }

    private func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }
}
