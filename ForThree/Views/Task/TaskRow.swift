import SwiftUI

struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void
    let onDelete: () -> Void

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "M/d"
        return f
    }()

    var body: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(colorForMode(task.mode))
                .frame(width: 4)
                .clipShape(RoundedRectangle(cornerRadius: 2))

            Button(action: {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                withAnimation(.spring()) {
                    onToggle()
                }
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isCompleted ? .brandOrange : .textSecondary)
                    .font(.system(size: 22))
            }
            .accessibilityLabel(task.isCompleted ? "완료 취소" : "완료하기")

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(task.isCompleted ? .textSecondary : .textPrimary)
                    .strikethrough(task.isCompleted)

                if let dueDate = task.dueDate {
                    Text(dateFormatter.string(from: dueDate))
                        .font(.system(size: 12))
                        .foregroundStyle(.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.divider.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }

            Spacer()

            Text(task.priority.dot)
                .font(.system(size: 10))
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(Color.sandBeige)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                withAnimation(.spring()) {
                    onDelete()
                }
            } label: {
                Label("삭제", systemImage: "trash")
            }
        }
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
    VStack(spacing: 8) {
        TaskRow(
            task: TaskItem(title: "회의 준비", mode: .city, dueDate: Date(), priority: .high),
            onToggle: {},
            onDelete: {}
        )
        TaskRow(
            task: TaskItem(title: "텃밭 가꾸기", mode: .rural, priority: .low, isCompleted: true),
            onToggle: {},
            onDelete: {}
        )
    }
    .padding()
}
