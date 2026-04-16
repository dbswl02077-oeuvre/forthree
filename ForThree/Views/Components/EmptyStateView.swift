import SwiftUI

struct EmptyStateView: View {
    let message: String
    let buttonTitle: String?
    let action: (() -> Void)?

    init(message: String, buttonTitle: String? = nil, action: (() -> Void)? = nil) {
        self.message = message
        self.buttonTitle = buttonTitle
        self.action = action
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(message)
                .font(.system(size: 16))
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            if let buttonTitle, let action {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.brandOrange)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.brandOrangeSoft.opacity(0.5))
                        .clipShape(Capsule())
                }
                .accessibilityLabel(buttonTitle)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    EmptyStateView(
        message: "오늘 할 일이 없어요\n여유를 즐겨요 🌿",
        buttonTitle: "할일 추가"
    ) {}
}
