import Foundation

// MARK: - Top-Level API Response

struct RandomUserResponse: Codable {
    let results: [UserProfile]
}

// MARK: - User Profile

struct UserProfile: Codable, Identifiable {
    var id: String { login.uuid }
    let login: Login
    let name: Name
    let dob: Dob
    let location: Location
    let picture: Picture
    let email: String
    let phone: String
    let gender: String

    var fullName: String { "\(name.first) \(name.last)" }
    var locationString: String { "\(location.city), \(location.state)" }
}

// MARK: - Nested Types

struct Login: Codable {
    let uuid: String
}

struct Name: Codable {
    let first: String
    let last: String
}

struct Dob: Codable {
    let age: Int
}

struct Location: Codable {
    let city: String
    let state: String
    let country: String
}

struct Picture: Codable {
    let large: String
    let medium: String
    let thumbnail: String
}
