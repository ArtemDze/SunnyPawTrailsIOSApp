//
//  MainTabView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var trainViewModel = TrainViewModel()
    @State private var sessionLesson: Lesson?
    @State private var showTrainFlow = false
    @State private var tabBarVisible = false

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill", "Home"),
        ("list.star", "Programs"),
        ("heart.fill", "Care"),
        ("chart.bar.fill", "Progress"),
        ("pawprint.fill", "Profile")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 80)

            floatingTabBar
                .offset(y: tabBarVisible ? 0 : 100)
                .opacity(tabBarVisible ? 1 : 0)
        }
        .ignoresSafeArea(.keyboard)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.15)) {
                tabBarVisible = true
            }
        }
        .fullScreenCover(isPresented: $showTrainFlow) {
            TrainView(
                viewModel: trainViewModel,
                sessionLesson: $sessionLesson,
                isPresented: $showTrainFlow
            )
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case 0:
            HomeView(
                onStartSession: startSession,
                onOpenTrainHub: openTrainHub,
                selectedTab: $selectedTab
            )
        case 1:
            ProgramsView(onStartLesson: startSession)
        case 2:
            CareTabView()
        case 3:
            ProgressTabView()
        case 4:
            ProfileView()
        default:
            HomeView(
                onStartSession: startSession,
                onOpenTrainHub: openTrainHub,
                selectedTab: $selectedTab
            )
        }
    }

    private var floatingTabBar: some View {
        HStack(spacing: 4) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                tabButton(index: index, icon: tab.icon, label: tab.label)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay { Capsule().strokeBorder(PawColors.glassStroke, lineWidth: 1) }
                .shadow(color: PawShadow.medium, radius: 20, y: 8)
        }
        .padding(.horizontal, PawSpacing.md)
        .padding(.bottom, PawSpacing.sm)
    }

    private func tabButton(index: Int, icon: String, label: String) -> some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.72)) { selectedTab = index }
            HapticService.selection()
        } label: {
            VStack(spacing: 3) {
                ZStack {
                    if selectedTab == index {
                        Capsule()
                            .fill(PawColors.teal.opacity(0.18))
                            .frame(width: 48, height: 28)
                    }
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: selectedTab == index ? .semibold : .regular))
                        .symbolEffect(.bounce, value: selectedTab == index)
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
                Text(label)
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(selectedTab == index ? PawColors.tealDark : .secondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func startSession(_ lesson: Lesson) {
        sessionLesson = lesson
        showTrainFlow = true
    }

    private func openTrainHub() {
        showTrainFlow = true
    }
}
