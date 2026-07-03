//
//  PawPrintShape.swift
//  Sunny Paw Trails
//

import SwiftUI

struct PawPrintShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        // Main pad
        let padRect = CGRect(x: w * 0.2, y: h * 0.35, width: w * 0.6, height: h * 0.55)
        path.addEllipse(in: padRect)

        // Toes
        let toeSize = w * 0.22
        let toes: [(CGFloat, CGFloat)] = [
            (0.12, 0.05), (0.38, 0.0), (0.62, 0.0), (0.86, 0.05)
        ]
        for (xRatio, yRatio) in toes {
            path.addEllipse(in: CGRect(
                x: w * xRatio - toeSize / 2,
                y: h * yRatio,
                width: toeSize,
                height: toeSize * 1.1
            ))
        }
        return path
    }
}

struct FloatingParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var isBone: Bool
    var opacity: Double
}

struct FloatingParticlesView: View {
    @State private var particles: [FloatingParticle] = []

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    Group {
                        if p.isBone {
                            Image(systemName: "bone.fill")
                                .font(.system(size: p.size))
                        } else {
                            PawPrintShape()
                                .frame(width: p.size, height: p.size)
                        }
                    }
                    .foregroundStyle(.white.opacity(p.opacity))
                    .position(x: p.x * geo.size.width, y: p.y * geo.size.height)
                }
            }
            .onAppear { spawnParticles() }
        }
        .accessibilityHidden(true)
    }

    private func spawnParticles() {
        particles = (0..<12).map { _ in
            FloatingParticle(
                x: CGFloat.random(in: 0.05...0.95),
                y: CGFloat.random(in: 0.1...0.9),
                size: CGFloat.random(in: 8...18),
                isBone: Bool.random(),
                opacity: Double.random(in: 0.08...0.22)
            )
        }
        animateParticles()
    }

    private func animateParticles() {
        for index in particles.indices {
            withAnimation(
                .easeInOut(duration: Double.random(in: 3...6))
                .repeatForever(autoreverses: true)
            ) {
                particles[index].y += CGFloat.random(in: -0.08...0.08)
                particles[index].opacity = Double.random(in: 0.05...0.25)
            }
        }
    }
}
