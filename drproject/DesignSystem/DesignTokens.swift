//
//  DesignTokens.swift
//  Sunny Paw Trails
//

import SwiftUI

enum PawColors {
    static let amber = Color(red: 1.0, green: 0.76, blue: 0.42)
    static let amberDark = Color(red: 0.93, green: 0.55, blue: 0.18)
    static let teal = Color(red: 0.32, green: 0.82, blue: 0.82)
    static let tealDark = Color(red: 0.14, green: 0.58, blue: 0.62)
    static let coral = Color(red: 0.98, green: 0.42, blue: 0.44)
    static let sage = Color(red: 0.48, green: 0.76, blue: 0.58)
    static let violet = Color(red: 0.58, green: 0.48, blue: 0.92)
    static let cream = Color(red: 1.0, green: 0.98, blue: 0.95)

    static let brandGradient = LinearGradient(
        colors: [amber, Color(red: 0.95, green: 0.62, blue: 0.45), teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let heroGradient = LinearGradient(
        colors: [
            Color(red: 0.98, green: 0.62, blue: 0.28),
            Color(red: 0.92, green: 0.48, blue: 0.38),
            Color(red: 0.28, green: 0.72, blue: 0.78)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmBackground = LinearGradient(
        colors: [cream, Color(red: 0.94, green: 0.98, blue: 0.99)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let warmBackgroundDark = LinearGradient(
        colors: [
            Color(red: 0.09, green: 0.08, blue: 0.10),
            Color(red: 0.06, green: 0.10, blue: 0.12)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let glassStroke = LinearGradient(
        colors: [.white.opacity(0.55), .white.opacity(0.08)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func masteryColor(for level: MasteryLevel) -> Color {
        switch level {
        case .needsPractice: return coral
        case .learning: return amber
        case .mastered: return sage
        }
    }

    static func difficultyColor(for difficulty: Difficulty) -> Color {
        switch difficulty {
        case .easy: return sage
        case .medium: return amber
        case .hard: return coral
        }
    }

    static func categoryAccent(_ category: ProgramCategory) -> Color {
        switch category {
        case .basicObedience: return teal
        case .leashTraining: return violet
        case .tricks: return amber
        case .behaviorFixes: return coral
        }
    }
}

enum PawShadow {
    static let soft = Color.black.opacity(0.06)
    static let medium = Color.black.opacity(0.10)
    static let glow = PawColors.amber.opacity(0.35)
}

enum PawSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

enum PawRadius {
    static let sm: CGFloat = 10
    static let md: CGFloat = 14
    static let lg: CGFloat = 20
    static let xl: CGFloat = 28
    static let full: CGFloat = 999
}

enum PawTypography {
    static let display = Font.system(size: 34, weight: .bold, design: .rounded)
    static let largeTitle = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let title = Font.system(.title2, design: .rounded, weight: .semibold)
    static let headline = Font.system(.headline, design: .rounded, weight: .semibold)
    static let body = Font.system(.body, design: .rounded)
    static let callout = Font.system(.callout, design: .rounded)
    static let caption = Font.system(.caption, design: .rounded)
    static let captionBold = Font.system(.caption, design: .rounded, weight: .semibold)
    static let micro = Font.system(size: 11, weight: .semibold, design: .rounded)
}
