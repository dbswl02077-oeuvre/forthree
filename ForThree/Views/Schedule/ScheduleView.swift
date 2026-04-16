import SwiftUI
import SwiftData

struct ScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ScheduleViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    scheduleContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .background(Color.bgBase)
            .navigationTitle("스케줄")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            if viewModel == nil {
                viewModel = ScheduleViewModel(modelContext: modelContext)
            }
        }
    }

    @ViewBuilder
    private func scheduleContent(vm: ScheduleViewModel) -> some View {
        VStack(spacing: 0) {
            Picker("뷰 모드", selection: Binding(
                get: { vm.viewMode },
                set: { vm.viewMode = $0 }
            )) {
                ForEach(ScheduleViewModel.ViewMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            .padding(.top, 8)

            if vm.viewMode == .weekly {
                weeklyView(vm: vm)
            } else {
                monthlyView(vm: vm)
            }
        }
        .sheet(item: Binding(
            get: { vm.selectedDayEntry },
            set: { vm.selectedDayEntry = $0 }
        )) { _ in
            DayDetailSheet(
                selectedDay: Binding(
                    get: { vm.selectedDayEntry },
                    set: { vm.selectedDayEntry = $0 }
                ),
                onSave: { vm.saveDayEntry() }
            )
            .presentationDetents([.medium])
        }
    }

    @ViewBuilder
    private func weeklyView(vm: ScheduleViewModel) -> some View {
        VStack(spacing: 12) {
            HStack {
                Button { vm.moveWeek(by: -1) } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(.textSecondary)
                }
                .accessibilityLabel("이전 주")

                Spacer()

                Text(vm.weekRangeString)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.textPrimary)

                Spacer()

                Button { vm.moveWeek(by: 1) } label: {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.textSecondary)
                }
                .accessibilityLabel("다음 주")
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            ScrollView {
                LazyVStack(spacing: 8) {
                    if vm.weekEntries.isEmpty {
                        EmptyStateView(
                            message: "아직 일정이 없어요\n4+3 패턴을 시작해볼까요?",
                            buttonTitle: "일정 추가"
                        ) {}
                    } else {
                        ForEach(vm.weekEntries, id: \.date) { entry in
                            DayCard(
                                date: entry.date,
                                mode: entry.mode,
                                note: entry.note
                            ) {
                                vm.selectDay(entry.date)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    @ViewBuilder
    private func monthlyView(vm: ScheduleViewModel) -> some View {
        VStack(spacing: 12) {
            HStack {
                Button { vm.moveMonth(by: -1) } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(.textSecondary)
                }
                .accessibilityLabel("이전 달")

                Spacer()

                Text(vm.monthTitle)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.textPrimary)

                Spacer()

                Button { vm.moveMonth(by: 1) } label: {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.textSecondary)
                }
                .accessibilityLabel("다음 달")
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            MonthlyCalendarView(monthDays: vm.monthDays) { date in
                vm.selectDay(date)
            }
            .padding(.horizontal, 20)

            Spacer()
        }
    }
}

#Preview {
    ScheduleView()
        .modelContainer(for: [DayEntry.self, UserProfile.self], inMemory: true)
}
