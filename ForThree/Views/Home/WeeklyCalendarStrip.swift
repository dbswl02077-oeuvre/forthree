import SwiftUI

struct WeeklyCalendarStrip: View {
    let weekDays: [(date: Date, mode: DayMode, isToday: Bool)]

    private let calendar = Calendar.current
    private let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "EEE"
        return f
    }()

    var body: some View {
        HStack(spacing: 6) {
            ForEach(weekDays, id: \.date) { day in
                VStack(spacing: 6) {
                    Text(dayFormatter.string(from: day.date))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(day.isToday ? .white : .textSecondary)

                    Text("\(calendar.component(.day, from: day.date))")
                        .font(.system(size: 16, weight: day.isToday ? .bold : .medium))
                        .foregroundStyle(day.isToday ? .white : .textPrimary)
                }
                .frame(width: 40, height: 60)
                .background(backgroundColor(for: day))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func backgroundColor(for day: (date: Date, mode: DayMode, isToday: Bool)) -> Color {
        if day.isToday {
            return .brandOrange
        }
        return day.mode == .rural
            ? Color.forestGreen.opacity(0.15)
            : Color.skyBlue.opacity(0.15)
    }
}

#Preview {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    let days: [(Date, DayMode, Bool)] = (0..<7).map { offset in
        let date = calendar.date(byAdding: .day, value: offset, to: today)!
        return (date, offset >= 4 ? DayMode.rural : DayMode.city, offset == 0)
    }
    WeeklyCalendarStrip(weekDays: days)
        .padding()
}
