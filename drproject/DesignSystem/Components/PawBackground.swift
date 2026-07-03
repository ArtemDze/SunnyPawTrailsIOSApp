//
//  PawBackground.swift
//  Sunny Paw Trails
//

import SwiftUI

struct PawBackground: View {
    var style: Style = .standard

    enum Style {
        case standard
        case calm
    }

    @Environment(\.colorScheme) private var colorScheme
    @State private var blobOffset1: CGSize = .zero
    @State private var blobOffset2: CGSize = .zero
    @State private var blobOffset3: CGSize = .zero

    var body: some View {
        ZStack {
            (colorScheme == .dark ? PawColors.warmBackgroundDark : PawColors.warmBackground)
                .ignoresSafeArea()

            switch style {
            case .standard:
                TrailSceneLayer().ignoresSafeArea()
                AmbientPawDecor().ignoresSafeArea()
                blobLayer
            case .calm:
                TrailSceneLayer(showsFloatingProps: false, showsSteppingStones: false).ignoresSafeArea()
            }
        }
        .onAppear {
            if style == .standard { animateBlobs() }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var blobLayer: some View {
        Circle()
            .fill(PawColors.amber.opacity(colorScheme == .dark ? 0.12 : 0.22))
            .frame(width: 280, height: 280)
            .blur(radius: 60)
            .offset(x: -120 + blobOffset1.width, y: -220 + blobOffset1.height)

        Circle()
            .fill(PawColors.teal.opacity(colorScheme == .dark ? 0.10 : 0.18))
            .frame(width: 240, height: 240)
            .blur(radius: 55)
            .offset(x: 140 + blobOffset2.width, y: -80 + blobOffset2.height)

        Circle()
            .fill(PawColors.violet.opacity(colorScheme == .dark ? 0.08 : 0.10))
            .frame(width: 200, height: 200)
            .blur(radius: 50)
            .offset(x: -80 + blobOffset3.width, y: 320 + blobOffset3.height)
    }

    private func animateBlobs() {
        withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
            blobOffset1 = CGSize(width: 20, height: 15)
        }
        withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
            blobOffset2 = CGSize(width: -18, height: 22)
        }
        withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
            blobOffset3 = CGSize(width: 14, height: -16)
        }
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PawTypography.title)
                if let subtitle {
                    Text(subtitle)
                        .font(PawTypography.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(PawTypography.captionBold)
                    .foregroundStyle(PawColors.tealDark)
            }
        }
    }
}

struct PillChip: View {
    let title: String
    let isSelected: Bool
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption.weight(.semibold))
                }
                Text(title)
                    .font(PawTypography.captionBold)
            }
            .padding(.horizontal, PawSpacing.sm + 2)
            .padding(.vertical, PawSpacing.xs + 2)
            .background {
                if isSelected {
                    Capsule().fill(PawColors.brandGradient)
                } else {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 0.5)
                        }
                }
            }
            .foregroundStyle(isSelected ? .white : .primary)
            .shadow(color: isSelected ? PawShadow.glow : .clear, radius: 8, y: 3)
        }
        .buttonStyle(SpringButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    ZStack {
        PawBackground()
        VStack(spacing: 16) {
            SectionHeader(title: "Recommended", subtitle: "Pick up where you left off", actionTitle: "See all") {}
            HStack {
                PillChip(title: "All", isSelected: true) {}
                PillChip(title: "Tricks", isSelected: false, icon: "star.fill") {}
            }
        }
        .padding()
    }
}
