import Foundation

struct SanityProject: Identifiable, Codable, Hashable {
    let id: String
    let displayName: String
    let studioHost: String?
    let organizationId: String?
    let members: [Member]?

    var studioURL: URL? {
        if let host = studioHost, !host.isEmpty {
            return URL(string: "https://\(host).sanity.studio")
        }
        return nil
    }

    var manageURL: URL {
        URL(string: "https://www.sanity.io/manage/project/\(id)")!
    }

    var isActive: Bool {
        studioHost != nil && !(studioHost?.isEmpty ?? true)
    }

    struct Member: Codable, Hashable {
        let id: String
        let role: String?
    }
}
