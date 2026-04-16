import SwiftUI
import SwiftData

struct TaskView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: TaskViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    taskContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .background(Color.bgBase)
            .navigationTitle("할일")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            if viewModel == nil {
                viewModel = TaskViewModel(modelContext: modelContext)
            } else {
                viewModel?.loadTasks()
            }
        }
    }

    @ViewBuilder
    private func taskContent(vm: TaskViewModel) -> some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                Picker("필터", selection: Binding(
                    get: { vm.filterMode },
                    set: {
                        vm.filterMode = $0
                        vm.loadTasks()
                    }
                )) {
                    ForEach(TaskViewModel.FilterMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Progress bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(vm.completedCount)/\(vm.totalCount) 완료")
                            .font(.system(size: 13))
                            .foregroundStyle(.textSecondary)
                        Spacer()
                        Text("\(Int(vm.progress * 100))%")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.brandOrange)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.divider)
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.brandOrange)
                                .frame(width: geo.size.width * vm.progress, height: 6)
                                .animation(.spring(), value: vm.progress)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                if vm.totalCount == 0 {
                    Spacer()
                    EmptyStateView(
                        message: "오늘 할 일이 없어요\n여유를 즐겨요 🌿",
                        buttonTitle: "할일 추가"
                    ) {
                        vm.showAddSheet = true
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            if !vm.todayTasks.isEmpty {
                                sectionHeader("오늘")
                                ForEach(vm.todayTasks, id: \.id) { task in
                                    TaskRow(task: task, onToggle: { vm.toggleTask(task) }, onDelete: { vm.deleteTask(task) })
                                }
                            }

                            if !vm.thisWeekTasks.isEmpty {
                                sectionHeader("이번 주")
                                ForEach(vm.thisWeekTasks, id: \.id) { task in
                                    TaskRow(task: task, onToggle: { vm.toggleTask(task) }, onDelete: { vm.deleteTask(task) })
                                }
                            }

                            if !vm.laterTasks.isEmpty {
                                sectionHeader("나중에")
                                ForEach(vm.laterTasks, id: \.id) { task in
                                    TaskRow(task: task, onToggle: { vm.toggleTask(task) }, onDelete: { vm.deleteTask(task) })
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 80)
                    }
                }
            }

            // FAB
            Button {
                vm.showAddSheet = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.brandOrange)
                    .clipShape(Circle())
                    .shadow(color: .brandOrange.opacity(0.3), radius: 8, y: 4)
            }
            .accessibilityLabel("할일 추가")
            .padding(.trailing, 20)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: Binding(
            get: { vm.showAddSheet },
            set: { vm.showAddSheet = $0 }
        )) {
            AddTaskSheet { title, mode, dueDate, priority, note in
                vm.addTask(title: title, mode: mode, dueDate: dueDate, priority: priority, note: note)
            }
            .presentationDetents([.large])
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.textSecondary)
            .padding(.top, 8)
    }
}

#Preview {
    TaskView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
