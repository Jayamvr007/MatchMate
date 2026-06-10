import SwiftUI

/// Empty state shown when offline and no cached profiles exist.
struct EmptyStateView: View {

    let isOffline: Bool
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.mmPrimary.opacity(0.12), Color.mmSecondary.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: isOffline ? "wifi.slash" : "person.2.slash")
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.mmPrimary, Color.mmSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            // Title & Subtitle
            VStack(spacing: 10) {
                Text(isOffline ? "You're Offline" : "No Matches Yet")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.mmTextPrimary)

                Text(isOffline
                     ? "Connect to the internet to discover your first match."
                     : "We couldn't find any profiles right now. Try refreshing."
                )
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.mmTextSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)
            }

            // Retry Button
            if !isOffline {
                Button(action: onRetry) {
                    Label("Try Again", systemImage: "arrow.clockwise")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color.mmGradientStart, Color.mmGradientEnd],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                        .shadow(color: Color.mmPrimary.opacity(0.3), radius: 8, x: 0, y: 4)
                }
            }

            Spacer()
        }
    }
}
