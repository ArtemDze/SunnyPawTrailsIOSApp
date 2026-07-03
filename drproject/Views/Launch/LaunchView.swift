//
//  LaunchView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct LaunchView: View {
    @State private var pawOffset: CGFloat = -80
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var ballOffset: CGFloat = 0
    @State private var progress: Double = 0
    let onFinished: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.72, blue: 0.42),
                    Color(red: 0.95, green: 0.55, blue: 0.38),
                    Color(red: 0.45, green: 0.78, blue: 0.72)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            TrailSceneLayer()
                .opacity(0.55)
                .ignoresSafeArea()

            FloatingParticlesView().ignoresSafeArea()

            VStack(spacing: PawSpacing.xl) {
                Spacer()
                ZStack {
                    HStack(spacing: 28) {
                        ForEach(0..<4, id: \.self) { index in
                            Image(systemName: "pawprint.fill")
                                .font(.system(size: 22))
                                .foregroundStyle(.white.opacity(index == 3 ? 1 : 0.25 + Double(index) * 0.15))
                                .offset(y: index % 2 == 0 ? -4 : 4)
                        }
                    }
                    .offset(x: pawOffset)

                    VStack(spacing: PawSpacing.md) {
                        MascotAvatar(size: 96)
                        Text(L10n.appName)
                            .font(PawTypography.display)
                            .foregroundStyle(.white)
                        Text(L10n.appTagline)
                            .font(PawTypography.caption)
                            .foregroundStyle(.white.opacity(0.88))
                    }
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                }
                .frame(height: 200)
                Spacer()
                VStack(spacing: PawSpacing.sm) {
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.2)).frame(width: 220, height: 8)
                        Capsule().fill(.white).frame(width: max(8, 220 * progress), height: 8)
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "tennisball.fill")
                            .foregroundStyle(PawColors.sage)
                            .offset(x: ballOffset)
                        Text("Preparing your sunny trails…")
                            .font(PawTypography.caption)
                            .foregroundStyle(.white.opacity(0.88))
                    }
                }
                .padding(.bottom, PawSpacing.xxl)
            }
        }
        .onAppear { runLaunchSequence() }
    }

    private func runLaunchSequence() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.68)) { logoScale = 1; logoOpacity = 1 }
        withAnimation(.easeInOut(duration: 1.4)) { pawOffset = 60 }
        withAnimation(.easeInOut(duration: 1.8)) { progress = 1; ballOffset = 180 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { onFinished() }
        }
    }
}
