//
//  CardView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct CardView<Content: View>: View {
    var padding: CGFloat = PawSpacing.md
    var style: CardStyle = .glass
    @ViewBuilder let content: () -> Content

    enum CardStyle { case glass, solid, elevated }

    var body: some View {
        content()
            .padding(padding)
            .background {
                Group {
                    if style == .glass {
                        RoundedRectangle(cornerRadius: PawRadius.lg, style: .continuous).fill(.ultraThinMaterial)
                    } else {
                        RoundedRectangle(cornerRadius: PawRadius.lg, style: .continuous).fill(PawColors.cardBackground)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: PawRadius.lg, style: .continuous))
            .overlay {
                if style == .glass {
                    RoundedRectangle(cornerRadius: PawRadius.lg, style: .continuous)
                        .strokeBorder(PawColors.glassStroke, lineWidth: 1)
                }
            }
            .shadow(color: PawShadow.soft, radius: 10, y: 4)
    }
}

struct HeroCard<Content: View>: View {
    @State private var sheenOffset: CGFloat = -1
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(PawSpacing.lg)
            .background {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous).fill(PawColors.heroGradient)
                    TrailPathShape()
                        .stroke(.white.opacity(0.12), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 120, height: 50)
                        .offset(x: -20, y: -10)
                    Image(systemName: "tennisball.fill")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.2))
                        .offset(x: -36, y: -24)
                    RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous)
                        .fill(LinearGradient(colors: [.white.opacity(0.22), .clear], startPoint: .topLeading, endPoint: .center))
                    RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [.clear, .white.opacity(0.18), .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .offset(x: sheenOffset * 300)
                        .mask(RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: PawRadius.xl, style: .continuous).strokeBorder(.white.opacity(0.22), lineWidth: 1)
            }
            .shadow(color: PawColors.amber.opacity(0.35), radius: 20, y: 10)
            .onAppear {
                withAnimation(.easeInOut(duration: 3.5).repeatForever(autoreverses: false)) {
                    sheenOffset = 1.2
                }
            }
    }
}

struct BentoStatTile: View {
    let icon: String
    let value: String
    let label: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: PawSpacing.xs) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous))
                .symbolEffect(.bounce, value: value)
            Spacer(minLength: 0)
            AnimatedStatText(value: value)
            Text(label).font(PawTypography.micro).foregroundStyle(.secondary).textCase(.uppercase)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PawSpacing.sm + 2)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous).strokeBorder(.white.opacity(0.3), lineWidth: 0.5)
        }
    }
}
