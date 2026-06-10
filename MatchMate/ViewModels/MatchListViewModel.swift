import Foundation
import Combine
import SwiftUI

/// Central ViewModel for the match list screen.
/// Follows MVVM — no business logic in any View.
/// Uses Combine for reactive data flow throughout.
@MainActor
final class MatchListViewModel: ObservableObject {

    // MARK: - Published State

    @Published var profiles: [MatchProfile] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isOffline: Bool = false
    @Published var selectedFilter: FilterOption = .all

    // MARK: - Filter Options

    enum FilterOption: String, CaseIterable {
        case all      = "All"
        case accepted = "Accepted"
        case declined = "Declined"
    }

    // MARK: - Computed: Filtered Profiles

    var filteredProfiles: [MatchProfile] {
        switch selectedFilter {
        case .all:
            return profiles
        case .accepted:
            return profiles.filter { $0.matchStatus == .accepted }
        case .declined:
            return profiles.filter { $0.matchStatus == .declined }
        }
    }

    // MARK: - Computed Stats

    var acceptedCount: Int { profiles.filter { $0.matchStatus == .accepted }.count }
    var declinedCount: Int { profiles.filter { $0.matchStatus == .declined }.count }
    var pendingCount:  Int { profiles.filter { $0.matchStatus == .pending  }.count }

    // MARK: - Private

    private var cancellables = Set<AnyCancellable>()
    private let apiService      = APIService.shared
    private let coreDataManager = CoreDataManager.shared
    private let networkMonitor  = NetworkMonitor.shared

    // MARK: - Init

    init() {
        observeNetworkChanges()
        loadFromCache()
        if networkMonitor.isConnected {
            fetchFromAPI()
        }
    }

    // MARK: - Load from Cache (Instant)

    func loadFromCache() {
        profiles = coreDataManager.fetchAllProfiles()
    }

    // MARK: - Fetch from API

    func fetchFromAPI() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        apiService.fetchUsers()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.errorDescription
                    }
                },
                receiveValue: { [weak self] users in
                    guard let self else { return }
                    self.coreDataManager.upsertProfiles(users)
                    self.profiles = self.coreDataManager.fetchAllProfiles()
                }
            )
            .store(in: &cancellables)
    }

    // MARK: - Accept / Decline

    func accept(_ profile: MatchProfile) {
        guard let uuid = profile.uuid else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            coreDataManager.updateStatus(uuid: uuid, status: .accepted)
            loadFromCache()
        }
    }

    func decline(_ profile: MatchProfile) {
        guard let uuid = profile.uuid else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            coreDataManager.updateStatus(uuid: uuid, status: .declined)
            loadFromCache()
        }
    }

    // MARK: - Pull to Refresh

    func refresh() async {
        guard networkMonitor.isConnected else {
            errorMessage = "You're offline. Showing cached profiles."
            return
        }
        fetchFromAPI()
        try? await Task.sleep(nanoseconds: 800_000_000) // brief delay for UX
    }

    // MARK: - Network Observer

    private func observeNetworkChanges() {
        networkMonitor.$isConnected
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                self?.isOffline = !connected
                if connected {
                    // Back online — fetch fresh data and sync pending changes
                    self?.fetchFromAPI()
                    self?.syncPendingStatuses()
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Sync Pending (when reconnected)

    private func syncPendingStatuses() {
        let pending = coreDataManager.fetchUnsyncedProfiles()
        guard !pending.isEmpty else { return }

        // For randomuser.me (read-only API), we simulate a sync.
        // In a real app: POST each pending status to your backend here.
        for profile in pending {
            print("🔄 Syncing status for \(profile.fullName): \(profile.matchStatus.rawValue)")
            // Simulated: mark as synced immediately
            if let uuid = profile.uuid {
                coreDataManager.markSynced(uuid: uuid)
            }
        }
    }
}
