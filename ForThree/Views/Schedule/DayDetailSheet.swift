import SwiftUI

struct DayDetailSheet: View {
    @Binding var selectedDay: ScheduleViewModel.SelectedDay?
    let onSave: () -> Void

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "M월 d일 EEEE"
        return f
    }()

    var body: some View {
        NavigationStack {
            if let day = selectedDay {
                VStack(alignment: .leading, spacing: 24) {
                    Text(dateFormatter.string(from: day.date))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.textPrimary)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("모드")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)

                        Picker("모드", selection: Binding(
                            get: { selectedDay?.mode ?? .city },
                            set: { selectedDay?.mode = $0 }
                        )) {
                            Text("🏙 도시").tag(DayMode.city)
                            Text("🌿 농촌").tag(DayMode.rural)
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("메모")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)

                        TextEditor(text: Binding(
                            get: { selectedDay?.note ?? "" },
                            set: { selectedDay?.note = $0 }
                        ))
                        .font(.system(size: 15))
                        .frame(minHeight: 120)
                        .padding(12)
                        .background(Color.sandBeige)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Spacer()

                    Button {
                        onSave()
                    } label: {
                        Text("저장")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.brandOrange)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .accessibilityLabel("저장")
                }
                .padding(24)
            }
        }
    }
}

#Preview {
    DayDetailSheet(
        selectedDay: .constant(ScheduleViewModel.SelectedDay(
            date: Date(), mode: .rural, note: ""
        ))
    ) {}
}
