//
//  AppBranding.swift
//  Sunny Paw Trails
//

import SwiftUI

struct AppBrandLabel: View {
    var style: Style = .compact

    enum Style {
        case compact
        case hero
        case inline
    }

    var body: some View {
        switch style {
        case .compact:
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.appName)
                    .font(PawTypography.captionBold)
                    .foregroundStyle(PawColors.tealDark)
                Text(L10n.appTagline)
                    .font(PawTypography.micro)
                    .foregroundStyle(.secondary)
            }
        case .hero:
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(L10n.appName)
                        .font(PawTypography.display)
                        .foregroundStyle(.primary)
                    StarCharmBadge(size: 20)
                }
                Text(L10n.appTagline)
                    .font(PawTypography.body)
                    .foregroundStyle(.secondary)
            }
        case .inline:
            HStack(spacing: 6) {
                StarCharmBadge(size: 16)
                Text(L10n.appName)
                    .font(PawTypography.captionBold)
                    .foregroundStyle(PawColors.tealDark)
            }
        }
    }
}

struct ScreenHeader: View {
    let title: String
    var subtitle: String? = nil
    var showBrand: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if showBrand {
                AppBrandLabel(style: .inline)
            }
            Text(title)
                .font(PawTypography.display)
            if let subtitle {
                Text(subtitle)
                    .font(PawTypography.body)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
