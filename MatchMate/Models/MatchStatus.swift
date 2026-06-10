import Foundation

enum MatchStatus: String, CaseIterable {
    case pending  = "pending"
    case accepted = "accepted"
    case declined = "declined"

    var displayLabel: String {
        switch self {
        case .pending:  return "Pending"
        case .accepted: return "Member Accepted"
        case .declined: return "Member Declined"
        }
    }

    var icon: String {
        switch self {
        case .pending:  return ""
        case .accepted: return "checkmark.circle.fill"
        case .declined: return "xmark.circle.fill"
        }
    }
}
