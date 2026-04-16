import SwiftUI

struct PlaceDetailView: View {
    let place: RuralPlace

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Image area
                RoundedRectangle(cornerRadius: 0)
                    .fill(Color.sandBeige)
                    .frame(height: 200)
                    .overlay(
                        VStack {
                            Text(place.category.emoji)
                                .font(.system(size: 48))
                            Text(place.name)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.textPrimary)
                        }
                    )

                VStack(alignment: .leading, spacing: 16) {
                    // Name & Address
                    VStack(alignment: .leading, spacing: 6) {
                        Text(place.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.textPrimary)

                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 13))
                                .foregroundStyle(.textSecondary)
                            Text(place.address)
                                .font(.system(size: 14))
                                .foregroundStyle(.textSecondary)
                        }

                        Text(place.category.label)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.forestGreen)
                            .clipShape(Capsule())
                    }

                    // Rating
                    HStack(spacing: 4) {
                        Text("⭐ \(String(format: "%.1f", place.rating))")
                            .font(.system(size: 16, weight: .semibold))
                        Text("(\(place.reviewCount))")
                            .font(.system(size: 14))
                            .foregroundStyle(.textSecondary)
                        Spacer()
                        Text(place.priceRange.label)
                            .font(.system(size: 16))
                            .foregroundStyle(.textSecondary)
                    }

                    Divider()

                    // Nomad info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("노마드 정보")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.textPrimary)

                        infoRow(
                            icon: place.hasWifi ? "wifi" : "wifi.slash",
                            label: "WiFi",
                            value: place.hasWifi
                                ? "있음\(place.wifiSpeedMbps.map { " (\($0)Mbps)" } ?? "")"
                                : "없음",
                            isAvailable: place.hasWifi
                        )

                        infoRow(
                            icon: "powerplug.fill",
                            label: "콘센트",
                            value: place.hasPowerOutlet ? "있음" : "없음",
                            isAvailable: place.hasPowerOutlet
                        )

                        infoRow(
                            icon: "speaker.slash.fill",
                            label: "조용한 환경",
                            value: place.isQuiet ? "조용함" : "보통",
                            isAvailable: place.isQuiet
                        )

                        infoRow(
                            icon: "car.fill",
                            label: "주차",
                            value: place.hasParking ? "가능" : "불가",
                            isAvailable: place.hasParking
                        )

                        if let distance = place.distanceFromCityKm {
                            infoRow(
                                icon: "arrow.triangle.swap",
                                label: "도시에서 거리",
                                value: "\(Int(distance))km",
                                isAvailable: true
                            )
                        }
                    }

                    Spacer(minLength: 20)

                    Button {
                        // Navigate to schedule
                    } label: {
                        Text("스케줄에 추가")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.brandOrange)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .accessibilityLabel("스케줄에 추가")
                }
                .padding(.horizontal, 20)
            }
        }
        .background(Color.bgBase)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoRow(icon: String, label: String, value: String, isAvailable: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(isAvailable ? .forestGreen : .textSecondary)
                .frame(width: 24)

            Text(label)
                .font(.system(size: 15))
                .foregroundStyle(.textPrimary)

            Spacer()

            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(isAvailable ? .forestGreen : .textSecondary)
        }
        .padding(12)
        .background(Color.sandBeige)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        PlaceDetailView(place: RuralPlace(
            name: "평창 노마드 코워킹",
            category: .coworking,
            address: "강원도 평창군 봉평면 이효석길 12",
            latitude: 37.39,
            longitude: 128.39,
            hasWifi: true,
            wifiSpeedMbps: 100,
            hasPowerOutlet: true,
            isQuiet: true,
            hasParking: true,
            priceRange: .mid,
            rating: 4.5,
            reviewCount: 42,
            distanceFromCityKm: 180
        ))
    }
}
