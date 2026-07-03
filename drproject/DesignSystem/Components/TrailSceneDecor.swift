//
//  TrailSceneDecor.swift
//  Sunny Paw Trails
//

import SwiftUI

// MARK: - Sunset glow (from icon sky)

struct SunsetGlow: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var pulse = false

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        PawColors.amber.opacity(colorScheme == .dark ? 0.28 : 0.42),
                        PawColors.coral.opacity(colorScheme == .dark ? 0.12 : 0.18),
                        .clear
                    ],
                    center: .center,
                    startRadius: 10,
                    endRadius: 180
                )
            )
            .frame(width: 320, height: 320)
            .scaleEffect(pulse ? 1.04 : 1.0)
            .offset(x: 60, y: -280)
            .onAppear {
                withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
    }
}

// MARK: - Rolling hills (icon background)

struct HillCurveShape: Shape {
    var heightRatio: CGFloat = 0.35
    var curveBias: CGFloat = 0.28

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let h = rect.height * heightRatio
        path.move(to: CGPoint(x: 0, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control1: CGPoint(x: rect.width * curveBias, y: rect.maxY - h),
            control2: CGPoint(x: rect.width * (1 - curveBias), y: rect.maxY - h * 0.55)
        )
        path.closeSubpath()
        return path
    }
}

struct RollingHills: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                HillCurveShape(heightRatio: 0.32, curveBias: 0.3)
                    .fill(PawColors.sage.opacity(colorScheme == .dark ? 0.22 : 0.28))
                    .frame(height: 140)
                    .offset(y: 36)
                HillCurveShape(heightRatio: 0.24, curveBias: 0.22)
                    .fill(PawColors.sage.opacity(colorScheme == .dark ? 0.16 : 0.22))
                    .frame(height: 110)
                    .offset(y: 58)
                    .scaleEffect(x: -1, y: 1)
                HillCurveShape(heightRatio: 0.16, curveBias: 0.35)
                    .fill(PawColors.teal.opacity(colorScheme == .dark ? 0.10 : 0.14))
                    .frame(height: 80)
                    .offset(y: 78)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
        }
    }
}

// MARK: - Winding trail path

struct TrailPathShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.8))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.5, y: rect.height * 0.35),
            control1: CGPoint(x: rect.width * 0.15, y: rect.height * 0.5),
            control2: CGPoint(x: rect.width * 0.3, y: rect.height * 0.2)
        )
        path.addCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.1),
            control1: CGPoint(x: rect.width * 0.7, y: rect.height * 0.5),
            control2: CGPoint(x: rect.width * 0.85, y: rect.height * 0.0)
        )
        return path
    }
}

struct WindingTrail: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geo in
            TrailPathShape()
                .stroke(
                    Color(red: 0.72, green: 0.58, blue: 0.38).opacity(colorScheme == .dark ? 0.25 : 0.35),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .frame(width: geo.size.width * 0.45, height: 100)
                .offset(x: geo.size.width * 0.48, y: geo.size.height - 130)
        }
    }
}

// MARK: - Paw stepping stones (icon path detail)

struct PawSteppingStones: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var glowIndex = 0

    private let positions: [(CGFloat, CGFloat)] = [(0.62, 0.72), (0.7, 0.66), (0.78, 0.6), (0.86, 0.54)]

    var body: some View {
        GeometryReader { geo in
            ForEach(Array(positions.enumerated()), id: \.offset) { index, pos in
                ZStack {
                    Circle()
                        .fill(Color(red: 0.75, green: 0.62, blue: 0.42).opacity(colorScheme == .dark ? 0.35 : 0.5))
                        .frame(width: 22, height: 22)
                    PawPrintShape()
                        .fill(PawColors.tealDark.opacity(glowIndex == index ? 0.55 : 0.3))
                        .frame(width: 12, height: 12)
                }
                .position(x: geo.size.width * pos.0, y: geo.size.height * pos.1)
            }
        }
        .onAppear {
            Task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(1.8))
                    withAnimation(.easeInOut(duration: 0.6)) {
                        glowIndex = (glowIndex + 1) % positions.count
                    }
                }
            }
        }
    }
}

// MARK: - Tree silhouettes

struct TreeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY * 0.72))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY * 0.72))
        path.closeSubpath()
        path.addRect(CGRect(x: rect.midX - 3, y: rect.maxY * 0.7, width: 6, height: rect.height * 0.3))
        return path
    }
}

struct TrailTrees: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .bottom, spacing: 0) {
                TreeShape()
                    .fill(PawColors.sage.opacity(colorScheme == .dark ? 0.28 : 0.38))
                    .frame(width: 36, height: 52)
                    .offset(x: 24, y: -8)
                Spacer()
                TreeShape()
                    .fill(PawColors.sage.opacity(colorScheme == .dark ? 0.22 : 0.32))
                    .frame(width: 28, height: 42)
                    .offset(x: -30, y: -4)
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
}

// MARK: - Icon floating props: boots & tennis ball

struct IconFloatingProps: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var ballOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .bottom) {
                HStack(spacing: 2) {
                    Image(systemName: "shoe.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(Color(red: 0.55, green: 0.38, blue: 0.24).opacity(0.45))
                        .rotationEffect(.degrees(-12))
                    Image(systemName: "shoe.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(Color(red: 0.55, green: 0.38, blue: 0.24).opacity(0.45))
                        .scaleEffect(x: -1, y: 1)
                        .rotationEffect(.degrees(12))
                }
                .offset(x: 28, y: geo.size.height - 118)

                Spacer()

                Image(systemName: "tennisball.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(PawColors.sage.opacity(colorScheme == .dark ? 0.35 : 0.5))
                    .offset(x: -36, y: geo.size.height - 108 + ballOffset)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                ballOffset = -6
            }
        }
    }
}

// MARK: - Star charm (dog collar from icon)

struct StarCharmBadge: View {
    var size: CGFloat = 18

    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: size * 0.55, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                LinearGradient(
                    colors: [Color(red: 1.0, green: 0.84, blue: 0.35), PawColors.amber],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: Circle()
            )
            .shadow(color: PawColors.amber.opacity(0.4), radius: 4, y: 2)
    }
}

// MARK: - Mascot avatar from app icon art

struct MascotAvatar: View {
    var size: CGFloat = 64

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Image("MascotArt")
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .strokeBorder(PawColors.teal.opacity(0.5), lineWidth: 2.5)
                }
                .shadow(color: PawShadow.soft, radius: 8, y: 4)
            StarCharmBadge(size: size * 0.32)
                .offset(x: 4, y: 4)
        }
    }
}

// MARK: - Full trail scene layer

struct TrailSceneLayer: View {
    var showsFloatingProps: Bool = true
    var showsSteppingStones: Bool = true

    var body: some View {
        ZStack {
            SunsetGlow()
            RollingHills()
            TrailTrees()
            WindingTrail()
            if showsSteppingStones {
                PawSteppingStones()
            }
            if showsFloatingProps {
                IconFloatingProps()
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
