import SwiftUI

struct OnboardingIntroView: View {
    @State private var currentPage = 0
    @State private var showSetup = false

    private let pages: [(emoji: String, title: String, subtitle: String, description: String)] = [
        ("🏙", "도시 4일", "월~목, 도시에서 몰입하세요", "집중이 필요한 업무와 미팅은\n도시에서 효율적으로 처리하세요."),
        ("🌿", "농촌 3일", "금~일, 자연에서 재충전하세요", "자연 속에서 창의적인 작업과\n진정한 휴식을 경험하세요."),
        ("📊", "스마트 관리", "4+3 라이프를 한 앱에서", "스케줄, 장소, 할일까지\nForThree가 모두 관리해드려요.")
    ]

    var body: some View {
        if showSetup {
            SetupView()
        } else {
            introContent
        }
    }

    private var introContent: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    VStack(spacing: 20) {
                        Spacer()

                        Text(pages[index].emoji)
                            .font(.system(size: 80))

                        Text(pages[index].title)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.textPrimary)

                        Text(pages[index].subtitle)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.brandOrange)

                        Text(pages[index].description)
                            .font(.system(size: 16))
                            .foregroundStyle(.textSecondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)

                        Spacer()
                    }
                    .tag(index)
                    .padding(.horizontal, 32)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(currentPage == index ? Color.brandOrange : Color.divider)
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.bottom, 24)

            Button {
                withAnimation(.spring()) {
                    if currentPage < pages.count - 1 {
                        currentPage += 1
                    } else {
                        showSetup = true
                    }
                }
            } label: {
                Text(currentPage < pages.count - 1 ? "다음" : "시작하기")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.brandOrange)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .accessibilityLabel(currentPage < pages.count - 1 ? "다음" : "시작하기")
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .background(Color.bgBase)
    }
}

#Preview {
    OnboardingIntroView()
}
