import SwiftUI

struct MonthlyCalendarView: View {
    let monthDays: [ScheduleViewModel.MonthDay]
    let onDayTap: (Date) -> Void

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let weekdayLabels = ["일", "월", "화", "수", "목", "금", "토"]

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                ForEach(weekdayLabels, id: \.self) { label in
                    Text(label)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(monthDays) { day in
                    if let date = day.date {
                        Button {
                            onDayTap(date)
                        } label: {
                            Text("\(calendar.component(.day, from: date))")
                                .font(.system(size: 15, weight: calendar.isDateInToday(date) ? .bold : .regular))
                                .foregroundStyle(calendar.isDateInToday(date) ? .white : .textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 40)
                                .background(cellBackground(for: day, date: date))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    } else {
                        Color.clear
                            .frame(height: 40)
                    }
                }
            }
        }
    }

    private func cellBackground(for day: ScheduleViewModel.MonthDay, date: Date) -> Color {
        if calendar.isDateInToday(date) {
            return .brandOrange
        }
        switch day.mode {
        case .rural: return Color.forestGreen.opacity(0.15)
        case .city: return Color.skyBlue.opacity(0.15)
        case nil: return Color.clear
        }
    }
}

#Preview {
    MonthlyCalendarView(monthDays: []) { _ in }
        .padding()
}
