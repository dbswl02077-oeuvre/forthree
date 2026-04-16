import SwiftUI

struct PlaceCard: View {
    let place: RuralPlace
    let onToggleSaved: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.forestGreen.opacity(0.12))
                .frame(width: 60, height: 60)
                .overlay(
                    Text(place.category.emoji)
                        .font(.system(size: 24))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.textPrimary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text(place.category.label)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.forestGreen)
                        .clipShape(Capsule())

                    Image(systemName: place.hasWifi ? "wifi" : "wifi.slash")
                        .font(.system(size: 12))
                        .foregroundStyle(place.hasWifi ? .forestGreen : .textSecondary)

                    Text("⭐ \(String(format: "%.1f", place.rating))")
                        .font(.system(size: 12))
                        .foregroundStyle(.textSecondary)

                    Text(place.priceRange.label)
                        .font(.system(size: 12))
                        .foregroundStyle(.textSecondary)
                }
            }

            Spacer()

            Button(action: onToggleSaved) {
                Image(systemName: place.isSaved ? "heart.fill" : "heart")
                    .foregroundStyle(place.isSaved ? .brandOrange : .textSecondary)
                    .font(.system(size: 20))
            }
            .accessibilityLabel(place.isSaved ? "저장 취소" : "저장하기")
        }
        .padding(12)
        .background(Color.sandBeige)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}

#Preview {
    PlaceCard(
        place: RuralPlace(
            name: "평창 노마드 코워킹",
            category: .coworking,
            address: "강원도 평창군",
            latitude: 37.39,
            longitude: 128.39,
            hasWifi: true,
            rating: 4.5,
            reviewCount: 42
        ),
        onToggleSaved: {}
    )
    .padding()
}
