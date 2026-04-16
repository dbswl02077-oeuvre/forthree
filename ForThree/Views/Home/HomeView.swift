import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HomeViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    homeContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .background(Color.bgBase)
        }
        .onAppear {
            if viewModel == nil {
                viewModel = HomeViewModel(modelContext: modelContext)
            } else {
                viewModel?.loadData()
            }
        }
    }

    @ViewBuilder
    private func homeContent(vm: HomeViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Text("안녕하세요, \(vm.userName)님 👋")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.textPrimary)

                    Spacer()

                    Circle()
                        .fill(Color.brandOrange)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundStyle(.white)
                                .font(.system(size: 18))
                        )
                }

                // Mode Banner
                ModeStatusBanner(mode: vm.todayMode, locationName: vm.todayLocationName)

                // Weekly Calendar
                VStack(alignment: .leading, spacing: 12) {
                    Text("이번 주")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.textPrimary)

                    WeeklyCalendarStrip(weekDays: vm.weekDays)
                }

                // Today's Tasks
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("오늘 할 일")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.textPrimary)

                        Spacer()

                        Button("전체 보기") {}
                            .font(.system(size: 14))
                            .foregroundStyle(.brandOrange)
                    }

                    if vm.todayTasks.isEmpty {
                        EmptyStateView(message: "오늘 할 일이 없어요 🌿")
                    } else {
                        ForEach(vm.todayTasks, id: \.id) { task in
                            HStack(spacing: 12) {
                                Rectangle()
                                    .fill(colorForMode(task.mode))
                                    .frame(width: 3)

                                Button {
                                    let generator = UIImpactFeedbackGenerator(style: .light)
                                    generator.impactOccurred()
                                    withAnimation(.spring()) {
                                        vm.toggleTask(task)
                                    }
                                } label: {
                                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(task.isCompleted ? .brandOrange : .textSecondary)
                                        .font(.system(size: 22))
                                }
                                .accessibilityLabel(task.isCompleted ? "완료됨" : "미완료")

                                Text(task.title)
                                    .font(.system(size: 15))
                                    .foregroundStyle(task.isCompleted ? .textSecondary : .textPrimary)
                                    .strikethrough(task.isCompleted)

                                Spacer()
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(Color.sandBeige)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }

                // Recommended Places
                VStack(alignment: .leading, spacing: 12) {
                    Text("이번 주말, 여기 어때요?")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.textPrimary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(vm.recommendedPlaces, id: \.id) { place in
                                recommendedPlaceCard(place)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    private func recommendedPlaceCard(_ place: RuralPlace) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.forestGreen.opacity(0.15))
                .frame(height: 100)
                .overlay(
                    Text(place.category.emoji)
                        .font(.system(size: 32))
                )

            Text(place.name)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.textPrimary)
                .lineLimit(1)

            HStack(spacing: 4) {
                Text(place.category.emoji)
                    .font(.system(size: 12))
                Text(place.category.label)
                    .font(.system(size: 12))
                    .foregroundStyle(.textSecondary)

                Spacer()

                Text("⭐ \(String(format: "%.1f", place.rating))")
                    .font(.system(size: 12))
                    .foregroundStyle(.textSecondary)
            }
        }
        .frame(width: 200)
        .padding(12)
        .background(Color.sandBeige)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }

    private func colorForMode(_ mode: DayMode?) -> Color {
        switch mode {
        case .city: return .skyBlue
        case .rural: return .forestGreen
        case nil: return .brandOrange
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [DayEntry.self, TaskItem.self, RuralPlace.self, UserProfile.self], inMemory: true)
}
