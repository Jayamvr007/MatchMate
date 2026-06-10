import Foundation
import CoreData

// MARK: - MatchProfile Managed Object Subclass
// This file extends the auto-generated NSManagedObject subclass.
// The actual @NSManaged properties are defined in MatchMate.xcdatamodeld.

@objc(MatchProfile)
public class MatchProfile: NSManagedObject {

    // Computed helper: typed MatchStatus from raw string
    var matchStatus: MatchStatus {
        get { MatchStatus(rawValue: status ?? "pending") ?? .pending }
        set { status = newValue.rawValue }
    }

    // Computed full name
    var fullName: String {
        "\(firstName ?? "") \(lastName ?? "")"
    }

    // Computed location string
    var locationString: String {
        "\(city ?? ""), \(state ?? "")"
    }
}

// MARK: - Fetch Request Factory

extension MatchProfile {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MatchProfile> {
        return NSFetchRequest<MatchProfile>(entityName: "MatchProfile")
    }

    // All @NSManaged properties — must match MatchMate.xcdatamodeld exactly
    @NSManaged public var uuid: String?
    @NSManaged public var firstName: String?
    @NSManaged public var lastName: String?
    @NSManaged public var age: Int16
    @NSManaged public var city: String?
    @NSManaged public var state: String?
    @NSManaged public var country: String?
    @NSManaged public var email: String?
    @NSManaged public var phone: String?
    @NSManaged public var gender: String?
    @NSManaged public var thumbnailURL: String?
    @NSManaged public var largeImageURL: String?
    @NSManaged public var status: String?
    @NSManaged public var fetchedAt: Date?
    @NSManaged public var syncPending: Bool
}

extension MatchProfile: Identifiable {}
