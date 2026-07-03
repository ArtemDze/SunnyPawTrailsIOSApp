//
//  PrimaryButton.swift
//  Sunny Paw Trails
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var style: ButtonStyle = .primary
    var isLoading: Bool = false
    let action: () -> Void

    enum ButtonStyle { case primary, secondary, destructive, ghost }

    var body: some View {
        Button(action: action) {
            HStack(spacing: PawSpacing.xs) {
                if isLoading {
                    ProgressView().tint(foregroundColor)
                } else {
                    if let icon {
                        Image(systemName: icon).font(.body.weight(.semibold))
                    }
                    Text(title).font(PawTypography.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PawSpacing.sm + 4)
            .padding(.horizontal, PawSpacing.lg)
            .foregroundStyle(foregroundColor)
            .background { background }
            .clipShape(RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
            .overlay {
                if style == .primary {
                    RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous).strokeBorder(.white.opacity(0.25), lineWidth: 1)
                }
            }
            .shadow(color: style == .primary ? PawShadow.glow : .clear, radius: 12, y: 5)
        }
        .buttonStyle(SpringButtonStyle())
        .disabled(isLoading)
        .accessibilityLabel(title)
    }

    private var foregroundColor: Color {
        switch style {
        case .primary, .destructive: return .white
        case .secondary: return PawColors.tealDark
        case .ghost: return PawColors.amberDark
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .primary: PawColors.brandGradient
        case .secondary:
            RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous).fill(.ultraThinMaterial)
                .overlay { RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous).strokeBorder(PawColors.teal.opacity(0.3), lineWidth: 1) }
        case .destructive: PawColors.coral
        case .ghost: PawColors.amber.opacity(0.12)
        }
    }
}

struct SpringButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.62), value: configuration.isPressed)
    }
}
