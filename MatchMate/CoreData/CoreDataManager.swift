import CoreData
import Foundation

// MARK: - Core Data Stack

final class CoreDataManager {

    static let shared = CoreDataManager()

    // Persistent container — uses the MatchMate.xcdatamodeld schema
    let container: NSPersistentContainer

    var context: NSManagedObjectContext {
        container.viewContext
    }

    private init() {
        container = NSPersistentContainer(name: "MatchMate")
        container.loadPersistentStores { description, error in
            if let error = error {
                // In production: log via OSLog / Crashlytics
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        // Automatically merge changes from background contexts
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Save

    func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("⚠️ CoreData save error: \(error.localizedDescription)")
        }
    }

    // MARK: - Fetch All Profiles

    func fetchAllProfiles() -> [MatchProfile] {
        let request: NSFetchRequest<MatchProfile> = MatchProfile.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "fetchedAt", ascending: false)]
        do {
            return try context.fetch(request)
        } catch {
            print("⚠️ CoreData fetch error: \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Upsert from API

    /// Insert new profiles or update existing ones — never duplicates.
    func upsertProfiles(_ profiles: [UserProfile]) {
        for profile in profiles {
            let request: NSFetchRequest<MatchProfile> = MatchProfile.fetchRequest()
            request.predicate = NSPredicate(format: "uuid == %@", profile.id)
            request.fetchLimit = 1

            do {
                let existing = try context.fetch(request).first
                let entity = existing ?? MatchProfile(context: context)

                // Only overwrite meta fields — never touch status if already set
                entity.uuid         = profile.id
                entity.firstName    = profile.name.first
                entity.lastName     = profile.name.last
                entity.age          = Int16(profile.dob.age)
                entity.city         = profile.location.city
                entity.state        = profile.location.state
                entity.country      = profile.location.country
                entity.email        = profile.email
                entity.phone        = profile.phone
                entity.gender       = profile.gender
                entity.thumbnailURL = profile.picture.thumbnail
                entity.largeImageURL = profile.picture.large
                entity.fetchedAt    = Date()

                if existing == nil {
                    // Brand new profile — default to pending
                    entity.status      = MatchStatus.pending.rawValue
                    entity.syncPending = false
                }
            } catch {
                print("⚠️ CoreData upsert error for \(profile.id): \(error)")
            }
        }
        save()
    }

    // MARK: - Update Status

    func updateStatus(uuid: String, status: MatchStatus) {
        let request: NSFetchRequest<MatchProfile> = MatchProfile.fetchRequest()
        request.predicate = NSPredicate(format: "uuid == %@", uuid)
        request.fetchLimit = 1

        do {
            if let profile = try context.fetch(request).first {
                profile.status      = status.rawValue
                profile.syncPending = true   // Mark for server sync when online
                save()
            }
        } catch {
            print("⚠️ CoreData status update error: \(error)")
        }
    }

    // MARK: - Fetch Unsynced Profiles

    func fetchUnsyncedProfiles() -> [MatchProfile] {
        let request: NSFetchRequest<MatchProfile> = MatchProfile.fetchRequest()
        request.predicate = NSPredicate(format: "syncPending == true")
        do {
            return try context.fetch(request)
        } catch {
            print("⚠️ CoreData unsynced fetch error: \(error)")
            return []
        }
    }

    // MARK: - Mark as Synced

    func markSynced(uuid: String) {
        let request: NSFetchRequest<MatchProfile> = MatchProfile.fetchRequest()
        request.predicate = NSPredicate(format: "uuid == %@", uuid)
        request.fetchLimit = 1

        do {
            if let profile = try context.fetch(request).first {
                profile.syncPending = false
                save()
            }
        } catch {
            print("⚠️ CoreData markSynced error: \(error)")
        }
    }
}
