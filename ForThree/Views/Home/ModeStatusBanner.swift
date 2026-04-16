import SwiftUI

struct ModeStatusBanner: View {
    let mode: DayMode
    let locationName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(mode == .rural ? "🌿 농촌 모드" : "🏙 도시 모드")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))

            Text(mode == .rural ? "자연에서 충전 중입니다" : "오늘도 집중하는 하루")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)

            if let locationName, !locationName.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 12))
                    Text(locationName)
                        .font(.system(size: 14))
                }
                .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .frame(height: 140)
        .background(
            LinearGradient(
                colors: mode == .rural
                    ? [.forestGreen, Color(hex: "5A9B7A")]
                    : [.skyBlue, Color(hex: "7BB5E0")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}

#Preview {
    VStack(spacing: 16) {
        ModeStatusBanner(mode: .rural, locationName: "강원도 평창")
        ModeStatusBanner(mode: .city, locationName: nil)
    }
    .padding()
}
