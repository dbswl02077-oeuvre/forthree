import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ProfileViewModel?

    private let statColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    profileContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .background(Color.bgBase)
            .navigationTitle("프로필")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            if viewModel == nil {
                viewModel = ProfileViewModel(modelContext: modelContext)
            } else {
                viewModel?.loadData()
            }
        }
    }

    @ViewBuilder
    private func profileContent(vm: ProfileViewModel) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Circle()
                        .fill(Color.brandOrange)
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundStyle(.white)
                                .font(.system(size: 32))
                        )

                    Text(vm.profile?.name ?? "사용자")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.textPrimary)

                    Text(vm.profile?.baseCity ?? "서울")
                        .font(.system(size: 14))
                        .foregroundStyle(.textSecondary)
                }
                .padding(.top, 8)

                // Stats Grid
                LazyVGrid(columns: statColumns, spacing: 12) {
                    statCard(value: "\(vm.totalRuralDays)", label: "총 농촌 방문일", icon: "leaf.fill", color: .forestGreen)
                    statCard(value: "\(vm.completedTasks)", label: "완료한 할일", icon: "checkmark.circle.fill", color: .brandOrange)
                    statCard(value: "\(vm.savedPlaces)", label: "저장한 장소", icon: "bookmark.fill", color: .skyBlue)
                    statCard(value: "\(Int(vm.monthlyAchievementRate * 100))%", label: "이번 달 달성률", icon: "chart.bar.fill", color: .brandOrange)
                }
                .padding(.horizontal, 20)

                // Monthly Report
                VStack(alignment: .leading, spacing: 12) {
                    Text("이번 달 리포트")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.textPrimary)

                    HStack(spacing: 16) {
                        VStack(spacing: 4) {
                            Text("🏙")
                                .font(.system(size: 24))
                            Text("도시 \(vm.monthCityDays)일")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.skyBlue)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.skyBlue.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        VStack(spacing: 4) {
                            Text("🌿")
                                .font(.system(size: 24))
                            Text("농촌 \(vm.monthRuralDays)일")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.forestGreen)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.forestGreen.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(.horizontal, 20)

                // Achievement Badges
                VStack(alignment: .leading, spacing: 12) {
                    Text("성취 배지")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.textPrimary)
                        .padding(.horizontal, 20)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(vm.badges) { badge in
                                badgeCard(badge)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }

                // Settings
                VStack(alignment: .leading, spacing: 0) {
                    Text("설정")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.textPrimary)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 8)

                    VStack(spacing: 0) {
                        settingToggle(
                            icon: "bell.fill",
                            title: "농촌 이동 전날 알림",
                            isOn: Binding(
                                get: { vm.notificationsEnabled },
                                set: { vm.notificationsEnabled = $0 }
                            )
                        )

                        Divider().padding(.horizontal, 16)

                        settingRow(icon: "building.2.fill", title: "거점 도시 변경")

                        Divider().padding(.horizontal, 16)

                        settingLink(icon: "doc.text.fill", title: "개인정보처리방침")

                        Divider().padding(.horizontal, 16)

                        settingLink(icon: "doc.plaintext.fill", title: "이용약관")

                        Divider().padding(.horizontal, 16)

                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundStyle(.textSecondary)
                                .frame(width: 24)
                            Text("앱 버전")
                                .font(.system(size: 15))
                                .foregroundStyle(.textPrimary)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                                .font(.system(size: 15))
                                .foregroundStyle(.textSecondary)
                        }
                        .padding(16)
                    }
                    .background(Color.sandBeige)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 20)
                }

                Spacer(minLength: 20)
            }
        }
    }

    private func statCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.textPrimary)

            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.sandBeige)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }

    private func badgeCard(_ badge: ProfileViewModel.Badge) -> some View {
        VStack(spacing: 8) {
            Text(badge.isUnlocked ? badge.emoji : "🔒")
                .font(.system(size: 32))
                .grayscale(badge.isUnlocked ? 0 : 1)

            Text(badge.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(badge.isUnlocked ? .textPrimary : .textSecondary)

            if let progress = badge.progressMessage {
                Text(progress)
                    .font(.system(size: 11))
                    .foregroundStyle(.textSecondary)
            }
        }
        .frame(width: 100)
        .padding(.vertical, 16)
        .background(badge.isUnlocked ? Color.brandOrangeSoft.opacity(0.3) : Color.sandBeige)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func settingToggle(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.textSecondary)
                .frame(width: 24)
            Text(title)
                .font(.system(size: 15))
                .foregroundStyle(.textPrimary)
            Spacer()
            Toggle("", isOn: isOn)
                .tint(.brandOrange)
                .labelsHidden()
        }
        .padding(16)
    }

    private func settingRow(icon: String, title: String) -> some View {
        NavigationLink {
            // City change view placeholder
            Text("거점 도시 변경")
        } label: {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(.textSecondary)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 15))
                    .foregroundStyle(.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.textSecondary)
                    .font(.system(size: 13))
            }
            .padding(16)
        }
    }

    private func settingLink(icon: String, title: String) -> some View {
        Button {
            // Open URL
        } label: {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(.textSecondary)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 15))
                    .foregroundStyle(.textPrimary)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .foregroundStyle(.textSecondary)
                    .font(.system(size: 13))
            }
            .padding(16)
        }
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [UserProfile.self, DayEntry.self, TaskItem.self, RuralPlace.self], inMemory: true)
}
