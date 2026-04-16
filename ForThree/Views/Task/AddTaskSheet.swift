import SwiftUI

struct AddTaskSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var selectedMode: DayMode? = nil
    @State private var hasDueDate = false
    @State private var dueDate = Date()
    @State private var priority: Priority = .medium
    @State private var note = ""

    let onAdd: (String, DayMode?, Date?, Priority, String?) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("제목")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)
                        TextField("할 일을 입력하세요", text: $title)
                            .font(.system(size: 16))
                            .padding(16)
                            .background(Color.sandBeige)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("모드")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)

                        HStack(spacing: 8) {
                            modeButton("🏙 도시", mode: .city)
                            modeButton("🌿 농촌", mode: .rural)
                            modeButton("공통", mode: nil)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Toggle("마감일 설정", isOn: $hasDueDate)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)
                            .tint(.brandOrange)

                        if hasDueDate {
                            DatePicker(
                                "마감일",
                                selection: $dueDate,
                                displayedComponents: [.date]
                            )
                            .datePickerStyle(.graphical)
                            .tint(.brandOrange)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("우선순위")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)

                        Picker("우선순위", selection: $priority) {
                            Text("높음").tag(Priority.high)
                            Text("보통").tag(Priority.medium)
                            Text("낮음").tag(Priority.low)
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("메모")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)

                        TextEditor(text: $note)
                            .font(.system(size: 15))
                            .frame(minHeight: 80)
                            .padding(12)
                            .background(Color.sandBeige)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(24)
            }
            .background(Color.bgBase)
            .navigationTitle("할일 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                        .foregroundStyle(.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("추가") {
                        onAdd(
                            title,
                            selectedMode,
                            hasDueDate ? dueDate : nil,
                            priority,
                            note.isEmpty ? nil : note
                        )
                        dismiss()
                    }
                    .foregroundStyle(.brandOrange)
                    .fontWeight(.semibold)
                    .disabled(title.isEmpty)
                }
            }
        }
    }

    private func modeButton(_ label: String, mode: DayMode?) -> some View {
        Button {
            withAnimation(.spring()) {
                selectedMode = mode
            }
        } label: {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(selectedMode == mode ? .white : .textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(selectedMode == mode ? Color.brandOrange : Color.sandBeige)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview {
    AddTaskSheet { _, _, _, _, _ in }
}
