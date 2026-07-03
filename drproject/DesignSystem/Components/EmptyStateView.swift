//
//  EmptyStateView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: PawSpacing.lg) {
            ZStack {
                Circle()
                    .fill(PawColors.brandGradient.opacity(0.15))
                    .frame(width: 100, height: 100)
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundStyle(PawColors.brandGradient)
                    .symbolEffect(.pulse)
            }
            VStack(spacing: PawSpacing.xs) {
                Text(title).font(PawTypography.title).multilineTextAlignment(.center)
                Text(subtitle).font(PawTypography.body).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                PrimaryButton(title: actionTitle, icon: "arrow.right", action: action).frame(maxWidth: 240)
            }
        }
        .padding(PawSpacing.xl)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous).strokeBorder(PawColors.glassStroke, lineWidth: 1)
        }
    }
}
