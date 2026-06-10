import SwiftUI

/// Main screen — scrollable list of match cards with header, filter bar,
/// offline banner, stats summary, and pull-to-refresh.
struct MatchListView: View {

    @StateObject private var viewModel = MatchListViewModel()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {

                // ── Background ────────────────────────────────────────
                Color.mmBackground
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    // ── Offline Banner ────────────────────────────────
                    if viewModel.isOffline {
                        offlineBanner
                    }

                    // ── Stats Bar ─────────────────────────────────────
                    if !viewModel.profiles.isEmpty {
                        statsBar
                    }

                    // ── Filter Picker ─────────────────────────────────
                    filterBar

                    // ── Error Banner ──────────────────────────────────
                    if let error = viewModel.errorMessage {
                        errorBanner(message: error)
                    }

                    // ── Content ───────────────────────────────────────
                    contentArea
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.mmGradientStart, Color.mmGradientEnd],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text("MatchMate")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.mmGradientStart, Color.mmGradientEnd],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
        }

        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: 4) {
                // Connectivity indicator
                Circle()
                    .fill(viewModel.isOffline ? Color.mmOffline : Color.mmAccepted)
                    .frame(width: 8, height: 8)
                    .animation(.easeInOut(duration: 0.3), value: viewModel.isOffline)

                // Loading spinner
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                        .tint(Color.mmPrimary)
                }
            }
        }
    }

    // MARK: - Offline Banner

    private var offlineBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 13, weight: .semibold))
            Text("Offline — showing cached profiles")
                .font(.system(size: 13, weight: .medium))
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.mmOffline)
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.isOffline)
    }

    // MARK: - Stats Bar

    private var statsBar: some View {
        HStack(spacing: 0) {
            statChip(count: viewModel.profiles.count,   label: "Total",    color: .mmPrimary)
            Divider().frame(height: 28)
            statChip(count: viewModel.acceptedCount,    label: "Accepted", color: .mmAccepted)
            Divider().frame(height: 28)
            statChip(count: viewModel.declinedCount,    label: "Declined", color: .mmDeclined)
            Divider().frame(height: 28)
            statChip(count: viewModel.pendingCount,     label: "Pending",  color: .mmPending)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    private func statChip(count: Int, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(count)")
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.mmTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(MatchListViewModel.FilterOption.allCases, id: \.self) { option in
                    filterChip(option: option)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    private func filterChip(option: MatchListViewModel.FilterOption) -> some View {
        let isSelected = viewModel.selectedFilter == option

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                viewModel.selectedFilter = option
            }
        } label: {
            Text(option.rawValue)
                .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? .white : .mmTextSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected
                        ? AnyView(LinearGradient(
                            colors: [Color.mmGradientStart, Color.mmGradientEnd],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        : AnyView(Color.white)
                )
                .clipShape(Capsule())
                .shadow(
                    color: isSelected ? Color.mmPrimary.opacity(0.3) : Color.black.opacity(0.05),
                    radius: isSelected ? 6 : 2,
                    x: 0, y: 2
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Error Banner

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 13))
            Text(message)
                .font(.system(size: 12, weight: .medium))
                .lineLimit(2)
            Spacer()
            Button {
                withAnimation { viewModel.errorMessage = nil }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.mmDeclined.opacity(0.9))
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Content Area

    @ViewBuilder
    private var contentArea: some View {
        if viewModel.profiles.isEmpty && !viewModel.isLoading {
            EmptyStateView(isOffline: viewModel.isOffline) {
                viewModel.fetchFromAPI()
            }
        } else if viewModel.isLoading && viewModel.profiles.isEmpty {
            loadingSkeletons
        } else {
            matchList
        }
    }

    // MARK: - Match List

    private var matchList: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                let displayed = viewModel.filteredProfiles
                if displayed.isEmpty {
                    emptyFilterState
                } else {
                    ForEach(displayed) { profile in
                        MatchCardView(
                            profile: profile,
                            onAccept:  { viewModel.accept(profile) },
                            onDecline: { viewModel.decline(profile) }
                        )
                        .transition(
                            .asymmetric(
                                insertion:  .move(edge: .trailing).combined(with: .opacity),
                                removal:    .scale(scale: 0.9).combined(with: .opacity)
                            )
                        )
                    }
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    // MARK: - Empty Filter State

    private var emptyFilterState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 40))
                .foregroundColor(Color.mmTextSecondary.opacity(0.5))
            Text("No \(viewModel.selectedFilter.rawValue.lowercased()) profiles yet")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.mmTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    // MARK: - Loading Skeletons

    private var loadingSkeletons: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(0..<5, id: \.self) { _ in
                    SkeletonCardView()
                        .padding(.horizontal, 16)
                }
            }
            .padding(.top, 16)
        }
    }
}

// MARK: - Skeleton Loading Card

private struct SkeletonCardView: View {

    @State private var shimmerOffset: CGFloat = -300

    var body: some View {
        VStack(spacing: 0) {
            // Photo skeleton
            Rectangle()
                .fill(Color.gray.opacity(0.12))
                .frame(height: 240)
                .overlay(shimmer)

            // Info skeleton
            VStack(spacing: 10) {
                Capsule()
                    .fill(Color.gray.opacity(0.12))
                    .frame(width: 180, height: 20)
                    .overlay(shimmer)
                Capsule()
                    .fill(Color.gray.opacity(0.08))
                    .frame(width: 120, height: 14)
                    .overlay(shimmer)
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.08))
                    .frame(height: 46)
                    .overlay(shimmer)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
        .cardStyle()
        .onAppear { startShimmer() }
    }

    private var shimmer: some View {
        LinearGradient(
            colors: [.clear, .white.opacity(0.5), .clear],
            startPoint: .leading,
            endPoint: .trailing
        )
        .rotationEffect(.degrees(15))
        .offset(x: shimmerOffset)
        .clipped()
    }

    private func startShimmer() {
        withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
            shimmerOffset = 400
        }
    }
}

#Preview {
    MatchListView()
}
