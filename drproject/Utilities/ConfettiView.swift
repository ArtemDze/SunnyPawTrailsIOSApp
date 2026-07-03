//
//  ConfettiView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    let isActive: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Group {
                        if particle.isPaw {
                            PawPrintShape()
                                .fill(particle.color)
                                .frame(width: particle.size, height: particle.size)
                        } else {
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(particle.color)
                                .frame(width: particle.size, height: particle.size * 0.6)
                                .rotationEffect(.degrees(particle.rotation))
                        }
                    }
                    .position(particle.position)
                    .opacity(particle.opacity)
                }
            }
            .onChange(of: isActive) { _, active in
                if active { launchConfetti(in: geo.size) }
            }
            .onAppear {
                if isActive { launchConfetti(in: geo.size) }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func launchConfetti(in size: CGSize) {
        let colors: [Color] = [PawColors.amber, PawColors.teal, PawColors.coral, PawColors.sage, .white]
        particles = (0..<36).map { index in
            ConfettiParticle(
                color: colors[index % colors.count],
                size: CGFloat.random(in: 6...12),
                position: CGPoint(x: size.width / 2, y: size.height / 3),
                opacity: 1,
                isPaw: index % 4 == 0,
                rotation: Double.random(in: 0...360)
            )
        }

        for index in particles.indices {
            let angle = Double(index) / Double(particles.count) * 2 * .pi + Double.random(in: -0.3...0.3)
            let distance = CGFloat.random(in: 60...180)
            let targetX = size.width / 2 + cos(angle) * distance
            let targetY = size.height / 3 + sin(angle) * distance + CGFloat.random(in: 20...80)

            withAnimation(.easeOut(duration: Double.random(in: 1.0...1.6))) {
                particles[index].position = CGPoint(x: targetX, y: targetY)
                particles[index].opacity = 0
                particles[index].rotation += Double.random(in: 90...270)
            }
        }
    }
}

private struct ConfettiParticle: Identifiable {
    let id = UUID()
    let color: Color
    let size: CGFloat
    var position: CGPoint
    var opacity: Double
    var isPaw: Bool
    var rotation: Double
}
