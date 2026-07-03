//
//  PawAnimations.swift
//  Sunny Paw Trails
//

import SwiftUI

// MARK: - Staggered list entrance

struct StaggeredAppearModifier: ViewModifier {
    let index: Int
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 16)
            .scaleEffect(appeared ? 1 : 0.97)
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.8).delay(Double(index) * 0.07)) {
                    appeared = true
                }
            }
    }
}

// MARK: - Gentle CTA pulse (subtle, not aggressive)

struct GentlePulseModifier: ViewModifier {
    let isActive: Bool
    @State private var pulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(pulsing && isActive ? 1.03 : 1.0)
            .onAppear {
                guard isActive else { return }
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                    pulsing = true
                }
            }
            .onChange(of: isActive) { _, active in
                pulsing = false
                if active {
                    withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                        pulsing = true
                    }
                }
            }
    }
}

// MARK: - Animated stat counter

struct AnimatedStatText: View {
    let value: String
    var font: Font = .system(size: 22, weight: .bold, design: .rounded)

    @State private var displayed = "0"
    @State private var hasAnimated = false

    var body: some View {
        Text(displayed)
            .font(font)
            .contentTransition(.numericText())
            .onAppear {
                guard !hasAnimated else { return }
                hasAnimated = true
                if let numeric = Int(value.filter(\.isNumber)), value.allSatisfy({ $0.isNumber }) {
                    animateCount(to: numeric)
                } else {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        displayed = value
                    }
                }
            }
            .onChange(of: value) { _, newValue in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    displayed = newValue
                }
            }
    }

    private func animateCount(to target: Int) {
        let steps = min(target, 20)
        guard steps > 0 else {
            displayed = value
            return
        }
        for step in 1...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(step) * 0.04) {
                let current = Int(Double(target) * Double(step) / Double(steps))
                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                    displayed = "\(current)"
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(steps) * 0.04 + 0.05) {
            displayed = value
        }
    }
}

// MARK: - Success checkmark burst

struct SuccessBurstView: View {
    @State private var ringProgress: Double = 0
    @State private var checkScale: CGFloat = 0
    @State private var glowOpacity: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(PawColors.sage.opacity(0.25), lineWidth: 4)
                .frame(width: 110, height: 110)
            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(PawColors.sage, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 110, height: 110)
            Circle()
                .fill(PawColors.heroGradient)
                .frame(width: 96, height: 96)
                .shadow(color: PawShadow.glow, radius: 16)
                .overlay {
                    Circle()
                        .stroke(PawColors.sage.opacity(glowOpacity), lineWidth: 6)
                        .scaleEffect(1.15)
                }
            Image(systemName: "checkmark")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(.white)
                .scaleEffect(checkScale)
        }
        .onAppear { runAnimation() }
    }

    private func runAnimation() {
        withAnimation(.easeOut(duration: 0.7)) { ringProgress = 1 }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.6).delay(0.35)) { checkScale = 1 }
        withAnimation(.easeOut(duration: 0.5).delay(0.5)) { glowOpacity = 0.6 }
        withAnimation(.easeOut(duration: 0.8).delay(0.9)) { glowOpacity = 0 }
    }
}

// MARK: - Floating paw decor (ambient, low opacity)

struct AmbientPawDecor: View {
    @State private var offsets: [CGSize] = Array(repeating: .zero, count: 5)
    private let positions: [(CGFloat, CGFloat)] = [(0.12, 0.15), (0.82, 0.22), (0.7, 0.55), (0.18, 0.72), (0.5, 0.38)]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<5, id: \.self) { index in
                    PawPrintShape()
                        .fill(PawColors.teal.opacity(0.04))
                        .frame(width: 28, height: 28)
                        .rotationEffect(.degrees(Double(index) * 18 - 20))
                        .position(
                            x: geo.size.width * positions[index].0 + offsets[index].width,
                            y: geo.size.height * positions[index].1 + offsets[index].height
                        )
                }
            }
            .onAppear { startDrift() }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func startDrift() {
        for index in 0..<5 {
            withAnimation(
                .easeInOut(duration: Double.random(in: 4...7))
                .repeatForever(autoreverses: true)
            ) {
                offsets[index] = CGSize(
                    width: CGFloat.random(in: -12...12),
                    height: CGFloat.random(in: -10...10)
                )
            }
        }
    }
}

// MARK: - Tab transition

struct TabSlideTransition: ViewModifier {
    let tab: Int
    let selectedTab: Int

    func body(content: Content) -> some View {
        content
            .opacity(selectedTab == tab ? 1 : 0)
            .offset(x: selectedTab == tab ? 0 : (tab < selectedTab ? -24 : 24))
            .animation(.spring(response: 0.38, dampingFraction: 0.82), value: selectedTab)
    }
}

// MARK: - Bounce on value change

struct BounceOnChangeModifier: ViewModifier {
    let value: Int
    @State private var bounce = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(bounce ? 1.12 : 1.0)
            .onChange(of: value) { _, _ in
                withAnimation(.spring(response: 0.22, dampingFraction: 0.45)) { bounce = true }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7).delay(0.15)) { bounce = false }
            }
    }
}

// MARK: - View extensions

extension View {
    func staggeredAppear(index: Int) -> some View {
        modifier(StaggeredAppearModifier(index: index))
    }

    func gentlePulse(isActive: Bool = true) -> some View {
        modifier(GentlePulseModifier(isActive: isActive))
    }

    func tabSlideTransition(tab: Int, selectedTab: Int) -> some View {
        modifier(TabSlideTransition(tab: tab, selectedTab: selectedTab))
    }

    func bounceOnChange(_ value: Int) -> some View {
        modifier(BounceOnChangeModifier(value: value))
    }
}
