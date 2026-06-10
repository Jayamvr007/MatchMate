import SwiftUI

/// Accepts/Declined full-width status badge with icon and animation.
struct StatusBadgeView: View {

    let status: MatchStatus

    private var config: BadgeConfig {
        switch status {
        case .accepted:
            return BadgeConfig(
                label: "Member Accepted",
                icon: "checkmark.circle.fill",
                color: Color.mmAccepted,
                bgColor: Color.mmAccepted.opacity(0.12)
            )
        case .declined:
            return BadgeConfig(
                label: "Member Declined",
                icon: "xmark.circle.fill",
                color: Color.mmDeclined,
                bgColor: Color.mmDeclined.opacity(0.1)
            )
        case .pending:
            return BadgeConfig(
                label: "Pending",
                icon: "clock.fill",
                color: Color.mmPending,
                bgColor: Color.mmPending.opacity(0.1)
            )
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: config.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(config.color)

            Text(config.label)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(config.color)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(config.bgColor)
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(config.color.opacity(0.3), lineWidth: 1.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .transition(.scale(scale: 0.8).combined(with: .opacity))
    }

    // MARK: - Config

    private struct BadgeConfig {
        let label: String
        let icon: String
        let color: Color
        let bgColor: Color
    }
}

#Preview {
    VStack(spacing: 16) {
        StatusBadgeView(status: .accepted)
        StatusBadgeView(status: .declined)
    }
    .padding()
}
