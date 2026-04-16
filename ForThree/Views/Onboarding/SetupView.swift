import SwiftUI
import SwiftData

struct SetupView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var name = ""
    @State private var baseCity = "서울"
    @State private var selectedDays: Set<Int> = [5, 6, 0]

    private let cities = ["서울", "부산", "대구", "광주", "대전", "인천"]
    private let weekdays = [
        (0, "일"), (1, "월"), (2, "화"), (3, "수"),
        (4, "목"), (5, "금"), (6, "토")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("프로필 설정")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.textPrimary)
                        Text("4+3 라이프를 시작해볼까요?")
                            .font(.system(size: 16))
                            .foregroundStyle(.textSecondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("이름")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)
                        TextField("이름을 입력하세요", text: $name)
                            .font(.system(size: 16))
                            .padding(16)
                            .background(Color.sandBeige)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("거점 도시")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)
                        Picker("거점 도시", selection: $baseCity) {
                            ForEach(cities, id: \.self) { city in
                                Text(city).tag(city)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("농촌 요일 선택")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.textPrimary)
                        Text("자연에서 보낼 요일을 선택하세요")
                            .font(.system(size: 14))
                            .foregroundStyle(.textSecondary)

                        HStack(spacing: 8) {
                            ForEach(weekdays, id: \.0) { day in
                                let isSelected = selectedDays.contains(day.0)
                                Button {
                                    withAnimation(.spring()) {
                                        if isSelected {
                                            selectedDays.remove(day.0)
                                        } else {
                                            selectedDays.insert(day.0)
                                        }
                                    }
                                } label: {
                                    Text(day.1)
                                        .font(.system(size: 15, weight: .medium))
                                        .frame(width: 44, height: 44)
                                        .foregroundStyle(isSelected ? .white : .textPrimary)
                                        .background(isSelected ? Color.forestGreen : Color.sandBeige)
                                        .clipShape(Circle())
                                }
                                .accessibilityLabel("\(day.1)요일 \(isSelected ? "선택됨" : "선택안됨")")
                            }
                        }
                    }
                }
                .padding(24)
            }

            Button {
                saveProfile()
            } label: {
                Text("완료")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(name.isEmpty ? Color.divider : Color.brandOrange)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(name.isEmpty)
            .accessibilityLabel("완료")
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .background(Color.bgBase)
    }

    private func saveProfile() {
        let profile = UserProfile(
            name: name,
            baseCity: baseCity,
            defaultRuralDays: Array(selectedDays).sorted()
        )
        modelContext.insert(profile)
        try? modelContext.save()

        SampleDataService.insertSamplePlaces(into: modelContext)

        withAnimation(.spring()) {
            hasCompletedOnboarding = true
        }
    }
}

#Preview {
    SetupView()
        .modelContainer(for: UserProfile.self, inMemory: true)
}
