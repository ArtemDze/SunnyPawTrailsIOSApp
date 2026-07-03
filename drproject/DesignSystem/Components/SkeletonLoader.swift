//
//  SkeletonLoader.swift
//  Sunny Paw Trails
//

import SwiftUI

struct SkeletonLoader: View {
    var height: CGFloat = 16
    var cornerRadius: CGFloat = PawRadius.sm

    @State private var shimmer = false

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color.secondary.opacity(0.15))
            .frame(height: height)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.3), .clear],
                            startPoint: shimmer ? .leading : .trailing,
                            endPoint: shimmer ? .trailing : .leading
                        )
                    )
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    shimmer.toggle()
                }
            }
            .accessibilityHidden(true)
    }
}

struct SkeletonCard: View {
    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: PawSpacing.sm) {
                SkeletonLoader(height: 20)
                SkeletonLoader(height: 14)
                SkeletonLoader(height: 14)
                    .frame(width: 200)
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        SkeletonCard()
        SkeletonLoader(height: 120, cornerRadius: PawRadius.lg)
    }
    .padding()
}
