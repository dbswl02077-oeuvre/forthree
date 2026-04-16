import SwiftUI

struct WelcomeView: View {
    @State private var showOnboarding = false

    var body: some View {
        if showOnboarding {
            OnboardingIntroView()
        } else {
            welcomeContent
        }
    }

    private var welcomeContent: some View {
        ZStack {
            LinearGradient(
                colors: [.brandOrange, Color(hex: "FF9B6B")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Spacer()

                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.white)

                Text("ForThree")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)

                Text("4일은 도시에서, 3일은 자연에서")
                    .font(.system(size: 18))
                    .foregroundStyle(.white)

                Spacer()

                Button {
                    withAnimation(.spring()) {
                        showOnboarding = true
                    }
                } label: {
                    Text("시작하기")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.brandOrange)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .accessibilityLabel("시작하기")
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}

#Preview {
    WelcomeView()
}
