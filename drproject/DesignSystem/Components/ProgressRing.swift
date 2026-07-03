//
//  ProgressRing.swift
//  Sunny Paw Trails
//

import SwiftUI

struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 12
    var size: CGFloat = 120
    var gradient: LinearGradient = PawColors.brandGradient
    var label: String? = nil
    var subtitle: String? = nil

    private var clampedProgress: Double { min(max(progress, 0), 1) }

    var body: some View {
        ZStack {
            Circle().stroke(Color.secondary.opacity(0.12), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clampedProgress)
                .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: PawColors.teal.opacity(0.35), radius: 6)
                .animation(.spring(response: 0.7, dampingFraction: 0.75), value: clampedProgress)
            VStack(spacing: 2) {
                Text("\(Int(clampedProgress * 100))%")
                    .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                if let label {
                    Text(label).font(PawTypography.micro).foregroundStyle(.secondary).textCase(.uppercase)
                }
                if let subtitle {
                    Text(subtitle).font(PawTypography.captionBold).foregroundStyle(PawColors.tealDark)
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Int(clampedProgress * 100)) percent complete")
    }
}
