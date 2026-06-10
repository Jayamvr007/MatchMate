import SwiftUI
import SDWebImageSwiftUI

/// Individual profile card displayed in the match list.
/// Handles SDWebImage async image loading,
/// accept/decline buttons, and status badge transitions.
struct MatchCardView: View {

    let profile: MatchProfile
    let onAccept: () -> Void
    let onDecline: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // ── Profile Photo ──────────────────────────────────────────
            profileImageSection

            // ── Profile Info & Actions ─────────────────────────────────
            VStack(spacing: 16) {
                profileInfoSection
                Divider().opacity(0.4)
                actionSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
        .cardStyle()
        .padding(.horizontal, 16)
    }

    // MARK: - Photo Section

    private var profileImageSection: some View {
        ZStack(alignment: .bottom) {
            // SDWebImage loading
            WebImage(url: URL(string: profile.largeImageURL ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                // Skeleton shimmer placeholder
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.gray.opacity(0.15), Color.gray.opacity(0.08)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(
                        ProgressView()
                            .tint(Color.mmPrimary)
                    )
            }
            .transition(.opacity.animation(.easeIn(duration: 0.3)))
            .frame(height: 240)
            .clipped()

            // Gender pill badge
            if let gender = profile.gender {
                HStack(spacing: 4) {
                    Image(systemName: gender == "female" ? "venus" : "mars")
                        .font(.system(size: 11, weight: .bold))
                    Text(gender.capitalized)
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    (gender == "female" ? Color.mmPrimary : Color.blue)
                        .opacity(0.85)
                )
                .clipShape(Capsule())
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    // MARK: - Profile Info

    private var profileInfoSection: some View {
        VStack(spacing: 6) {
            // Full Name
            Text(profile.fullName)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.mmGradientStart, Color.mmGradientEnd],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .lineLimit(1)

            // Age + Location
            HStack(spacing: 8) {
                Label("\(profile.age)", systemImage: "birthday.cake")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.mmTextSecondary)

                Text("•")
                    .foregroundColor(.mmTextSecondary)

                Label(profile.locationString, systemImage: "mappin.and.ellipse")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.mmTextSecondary)
                    .lineLimit(1)
            }

            // Email (compact)
            if let email = profile.email {
                Label(email, systemImage: "envelope")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Color.mmTextSecondary.opacity(0.7))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .multilineTextAlignment(.center)
    }

    // MARK: - Action Section

    @ViewBuilder
    private var actionSection: some View {
        Group {
            switch profile.matchStatus {
            case .pending:
                HStack(spacing: 12) {
                    // Decline
                    Button(action: onDecline) {
                        Label("Decline", systemImage: "xmark")
                    }
                    .buttonStyle(DeclineButtonStyle())

                    // Accept
                    Button(action: onAccept) {
                        Label("Accept", systemImage: "checkmark")
                    }
                    .buttonStyle(AcceptButtonStyle())
                }
                .padding(.bottom, 2)

            case .accepted, .declined:
                StatusBadgeView(status: profile.matchStatus)
                    .padding(.bottom, 2)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: profile.matchStatus)
    }
}
