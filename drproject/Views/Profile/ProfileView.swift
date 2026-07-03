//
//  ProfileView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData
import PhotosUI

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage(AppStorageKeys.darkModeEnabled) private var darkModeEnabled = false
    @AppStorage(AppStorageKeys.useMetricUnits) private var useMetricUnits = true
    @AppStorage(AppStorageKeys.clickerEnabled) private var clickerEnabled = true
    @AppStorage(AppStorageKeys.hapticsEnabled) private var hapticsEnabled = true
    @AppStorage(AppStorageKeys.remindersEnabled) private var remindersEnabled = false
    @AppStorage(AppStorageKeys.reminderHour) private var reminderHour = 9
    @AppStorage(AppStorageKeys.reminderMinute) private var reminderMinute = 0
    @AppStorage(AppStorageKeys.weeklyGoalSessions) private var weeklyGoalSessions = 6

    @State private var viewModel = ProfileViewModel()
    @State private var showAddDog = false

    var body: some View {
        NavigationStack {
            ZStack {
                PawBackground()
                List {
                    aboutSection
                    dogsSection
                    achievementsSection
                    remindersSection
                    settingsSection
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(L10n.appName)
            .onAppear { viewModel.load(context: modelContext) }
            .onReceive(NotificationCenter.default.publisher(for: .statsDidUpdate)) { _ in
                viewModel.load(context: modelContext)
            }
            .sheet(isPresented: $showAddDog) { AddDogSheet(viewModel: viewModel) }
        }
    }

    private var aboutSection: some View {
        Section {
            VStack(alignment: .leading, spacing: PawSpacing.sm) {
                HStack(spacing: PawSpacing.sm) {
                    ZStack {
                        RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous)
                            .fill(PawColors.heroGradient)
                            .frame(width: 56, height: 56)
                        Image("MascotArt")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: PawRadius.md, style: .continuous))
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(L10n.appName)
                                .font(PawTypography.headline)
                            StarCharmBadge(size: 16)
                        }
                        Text(L10n.appTagline)
                            .font(PawTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Text("A sunny companion for walks, gentle lessons, daily care, and progress.")
                    .font(PawTypography.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, PawSpacing.xxs)
        }
    }

    private var dogsSection: some View {
        Section("My Dogs") {
            if viewModel.isLoading {
                SkeletonLoader(height: 44)
            } else if viewModel.dogs.isEmpty {
                Button("Add Your First Dog") { showAddDog = true }
            } else {
                ForEach(viewModel.dogs, id: \.id) { dog in
                    DogProfileRow(dog: dog, isActive: dog.isActive) {
                        viewModel.setActiveDog(dog, context: modelContext)
                    }
                }
                .onDelete { indexSet in
                    indexSet.forEach { viewModel.deleteDog(viewModel.dogs[$0], context: modelContext) }
                }

                Button { showAddDog = true } label: {
                    Label("Add Dog", systemImage: "plus.circle.fill")
                }
            }
        }
    }

    private var achievementsSection: some View {
        Section("Achievements") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PawSpacing.sm) {
                    ForEach(viewModel.allAchievements, id: \.0.id) { type, unlocked, date in
                        AchievementBadge(type: type, isUnlocked: unlocked, unlockedAt: date)
                    }
                }
                .padding(.vertical, PawSpacing.xxs)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
    }

    private var remindersSection: some View {
        Section("Training Reminders") {
            Toggle("Daily Reminder", isOn: $remindersEnabled)
                .onChange(of: remindersEnabled) { _, enabled in
                    Task { await handleReminderToggle(enabled) }
                }

            if remindersEnabled {
                DatePicker(
                    "Reminder Time",
                    selection: reminderBinding,
                    displayedComponents: .hourAndMinute
                )
                .onChange(of: reminderHour) { _, _ in Task { await scheduleReminder() } }
                .onChange(of: reminderMinute) { _, _ in Task { await scheduleReminder() } }
            }
        }
    }

    private var settingsSection: some View {
        Section("Settings") {
            Toggle("Dark Mode", isOn: $darkModeEnabled)
            Toggle("Clicker Sound", isOn: $clickerEnabled)
            Toggle("Haptic Feedback", isOn: $hapticsEnabled)
            Toggle("Metric Units", isOn: $useMetricUnits)

            Stepper("Weekly Goal: \(weeklyGoalSessions) sessions", value: $weeklyGoalSessions, in: 1...14)
        }
    }

    private var reminderBinding: Binding<Date> {
        Binding(
            get: {
                var components = DateComponents()
                components.hour = reminderHour
                components.minute = reminderMinute
                return Calendar.current.date(from: components) ?? .now
            },
            set: { date in
                reminderHour = Calendar.current.component(.hour, from: date)
                reminderMinute = Calendar.current.component(.minute, from: date)
            }
        )
    }

    private func handleReminderToggle(_ enabled: Bool) async {
        if enabled {
            let granted = await NotificationService.shared.requestAuthorization()
            if granted {
                await scheduleReminder()
            } else {
                remindersEnabled = false
            }
        } else {
            NotificationService.shared.cancelReminders()
        }
    }

    private func scheduleReminder() async {
        guard remindersEnabled, let dog = viewModel.activeDog else { return }
        await NotificationService.shared.scheduleDailyReminder(
            hour: reminderHour,
            minute: reminderMinute,
            dogName: dog.name
        )
    }
}

struct DogProfileRow: View {
    let dog: DogProfile
    let isActive: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: PawSpacing.sm) {
                dogAvatar
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(dog.name)
                            .font(PawTypography.headline)
                            .foregroundStyle(.primary)
                        if isActive {
                            Text("Active")
                                .font(PawTypography.captionBold)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(PawColors.teal.opacity(0.15))
                                .foregroundStyle(PawColors.tealDark)
                                .clipShape(Capsule())
                        }
                    }
                    Text("\(dog.breed) · \(dog.ageYears) yr · \(dog.skillLevel.displayName)")
                        .font(PawTypography.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(PawColors.coral)
                    Text("\(dog.streakCount)")
                        .font(PawTypography.captionBold)
                }
            }
        }
    }

    @ViewBuilder
    private var dogAvatar: some View {
        if let data = dog.photoData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(Circle())
        } else {
            Circle()
                .fill(PawColors.amber.opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: "dog.fill")
                        .foregroundStyle(PawColors.amberDark)
                }
        }
    }
}

struct AchievementBadge: View {
    let type: AchievementType
    let isUnlocked: Bool
    let unlockedAt: Date?

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                if isUnlocked {
                    Circle()
                        .fill(PawColors.amber.opacity(0.15))
                        .frame(width: 68, height: 68)
                        .scaleEffect(appeared ? 1 : 0.5)
                        .opacity(appeared ? 1 : 0)
                }
                Circle()
                    .fill(isUnlocked ? AnyShapeStyle(PawColors.brandGradient.opacity(0.25)) : AnyShapeStyle(Color.secondary.opacity(0.1)))
                    .frame(width: 60, height: 60)
                    .overlay { Circle().strokeBorder(isUnlocked ? PawColors.amber.opacity(0.4) : .clear, lineWidth: 1) }
                Image(systemName: type.icon)
                    .font(.title2)
                    .foregroundStyle(isUnlocked ? PawColors.amberDark : .secondary)
                    .symbolEffect(.bounce, value: isUnlocked && appeared)
            }
            Text(type.title)
                .font(PawTypography.caption)
                .multilineTextAlignment(.center)
                .frame(width: 72)
                .foregroundStyle(isUnlocked ? .primary : .secondary)
            if isUnlocked, let unlockedAt {
                Text(unlockedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(PawTypography.micro)
                    .foregroundStyle(.secondary)
            }
        }
        .opacity(isUnlocked ? 1 : 0.6)
        .scaleEffect(appeared ? 1 : 0.85)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                appeared = true
            }
        }
        .accessibilityLabel("\(type.title), \(isUnlocked ? "unlocked" : "locked")")
    }
}

struct AddDogSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: ProfileViewModel

    @State private var name = ""
    @State private var breed: DogBreed = .mixed
    @State private var age = 1
    @State private var skillLevel: SkillLevel = .beginner
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?

    var body: some View {
        NavigationStack {
            Form {
                Section("Photo") {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        HStack {
                            dogPhotoPreview
                            Text("Choose Photo")
                        }
                    }
                    .onChange(of: photoItem) { _, item in
                        Task { photoData = try? await item?.loadTransferable(type: Data.self) }
                    }
                }

                Section("Details") {
                    TextField("Name", text: $name)
                    Picker("Breed", selection: $breed) {
                        ForEach(DogBreed.allCases) { Text($0.displayName).tag($0) }
                    }
                    Stepper("Age: \(age)", value: $age, in: 0...20)
                    Picker("Skill Level", selection: $skillLevel) {
                        ForEach(SkillLevel.allCases) { Text($0.displayName).tag($0) }
                    }
                }
            }
            .navigationTitle("Add Dog")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.addDog(
                            name: name,
                            breed: breed.displayName,
                            age: age,
                            skillLevel: skillLevel,
                            photoData: photoData,
                            context: modelContext
                        )
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    @ViewBuilder
    private var dogPhotoPreview: some View {
        if let photoData, let uiImage = UIImage(data: photoData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(Circle())
        } else {
            Image(systemName: "camera.fill")
                .frame(width: 44, height: 44)
        }
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [DogProfile.self, UnlockedAchievement.self], inMemory: true)
}
