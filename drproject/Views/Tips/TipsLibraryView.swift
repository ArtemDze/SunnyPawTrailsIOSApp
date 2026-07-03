//
//  TipsLibraryView.swift
//  Sunny Paw Trails
//

import SwiftUI

struct TipsLibraryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: TipCategory?
    @State private var searchText = ""

    private var filteredTips: [TrainingTip] {
        var tips = TrainingTipService.allTips
        if let selectedCategory {
            tips = tips.filter { $0.category == selectedCategory }
        }
        if !searchText.isEmpty {
            tips = tips.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.body.localizedCaseInsensitiveContains(searchText)
            }
        }
        return tips
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: PawSpacing.lg) {
                        categoryFilter
                        if filteredTips.isEmpty {
                            EmptyStateView(
                                icon: "magnifyingglass",
                                title: "No tips found",
                                subtitle: "Try a different search or category."
                            )
                        } else {
                            ForEach(filteredTips) { tip in
                                TipCard(tip: tip)
                            }
                        }
                    }
                    .padding(PawSpacing.md)
                }
            }
            .navigationTitle(L10n.appName)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search tips")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(PawTypography.callout.weight(.semibold))
                }
            }
        }
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PawSpacing.xs) {
                PillChip(title: "All", isSelected: selectedCategory == nil) {
                    withAnimation(.spring(response: 0.3)) { selectedCategory = nil }
                }
                ForEach(TipCategory.allCases) { category in
                    PillChip(title: category.displayName, isSelected: selectedCategory == category, icon: category.icon) {
                        withAnimation(.spring(response: 0.3)) { selectedCategory = category }
                    }
                }
            }
        }
    }
}

struct TipCard: View {
    let tip: TrainingTip

    private var accent: Color {
        switch tip.category {
        case .fundamentals: return PawColors.teal
        case .motivation: return PawColors.amber
        case .health: return PawColors.sage
        case .breedSpecific: return PawColors.violet
        case .troubleshooting: return PawColors.coral
        }
    }

    var body: some View {
        CardView(style: .glass) {
            VStack(alignment: .leading, spacing: PawSpacing.sm) {
                HStack(spacing: PawSpacing.sm) {
                    ZStack {
                        RoundedRectangle(cornerRadius: PawRadius.sm, style: .continuous)
                            .fill(accent.opacity(0.16))
                            .frame(width: 44, height: 44)
                        Image(systemName: tip.icon)
                            .foregroundStyle(accent)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tip.title).font(PawTypography.headline)
                        Text(tip.category.displayName)
                            .font(PawTypography.micro)
                            .foregroundStyle(accent)
                            .textCase(.uppercase)
                    }
                    Spacer()
                }
                Text(tip.body)
                    .font(PawTypography.body)
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
            }
        }
    }
}

struct TipBannerCard: View {
    let tip: TrainingTip
    var action: (() -> Void)?

    private var accent: Color {
        switch tip.category {
        case .fundamentals: return PawColors.teal
        case .motivation: return PawColors.amber
        case .health: return PawColors.sage
        case .breedSpecific: return PawColors.violet
        case .troubleshooting: return PawColors.coral
        }
    }

    var body: some View {
        Group {
            if let action {
                Button(action: action) { cardContent(showChevron: true) }
                    .buttonStyle(SpringButtonStyle())
            } else {
                cardContent(showChevron: false)
            }
        }
    }

    private func cardContent(showChevron: Bool) -> some View {
        CardView(padding: PawSpacing.sm, style: .glass) {
            HStack(alignment: .top, spacing: PawSpacing.sm) {
                ZStack {
                    Circle().fill(accent.opacity(0.16)).frame(width: 40, height: 40)
                    Image(systemName: tip.icon).foregroundStyle(accent)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(tip.title).font(PawTypography.captionBold).foregroundStyle(.primary)
                    Text(tip.body).font(PawTypography.caption).foregroundStyle(.secondary).lineLimit(3)
                }
                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
