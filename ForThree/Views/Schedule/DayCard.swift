import SwiftUI

struct DayCard: View {
    let date: Date
    let mode: DayMode
    let note: String?
    let onTap: () -> Void

    private let calendar = Calendar.current
    private let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "EEE"
        return f
    }()

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                VStack(spacing: 2) {
                    Text("\(calendar.component(.day, from: date))")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.textPrimary)
                    Text(dayFormatter.string(from: date))
                        .font(.system(size: 13))
                        .foregroundStyle(.textSecondary)
                }
                .frame(width: 44)

                Text("\(mode.emoji) \(mode.label)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(mode == .rural ? .forestGreen : .skyBlue)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(mode == .rural
                                  ? Color.forestGreen.opacity(0.15)
                                  : Color.skyBlue.opacity(0.15))
                    )

                Spacer()

                if note != nil && !(note?.isEmpty ?? true) {
                    Image(systemName: "note.text")
                        .foregroundStyle(.brandOrange)
                        .font(.system(size: 16))
                } else {
                    Image(systemName: "square.and.pencil")
                        .foregroundStyle(.textSecondary.opacity(0.4))
                        .font(.system(size: 16))
                }
            }
            .padding(16)
            .background(
                mode == .rural
                    ? Color.forestGreen.opacity(0.08)
                    : Color.skyBlue.opacity(0.08)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(calendar.component(.day, from: date))일 \(mode.label) 모드")
    }
}

#Preview {
    VStack(spacing: 8) {
        DayCard(date: Date(), mode: .city, note: nil) {}
        DayCard(date: Date(), mode: .rural, note: "평창에서 작업") {}
    }
    .padding()
}
