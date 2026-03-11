import Foundation
import SwiftUI

@MainActor
final class SanityService: ObservableObject {
    @Published var projects: [SanityProject] = []
    @Published var isLoading = false
    @Published var error: String?

    private let baseURL = "https://api.sanity.io/v2021-06-07"

    func fetchProjects(token: String) async {
        guard !token.isEmpty else {
            error = "No API token configured."
            return
        }

        isLoading = true
        error = nil

        do {
            var request = URLRequest(url: URL(string: "\(baseURL)/projects")!)
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            request.setValue("Skogen/1.0", forHTTPHeaderField: "User-Agent")

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw SanityError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                throw SanityError.httpError(httpResponse.statusCode)
            }

            let decoded = try JSONDecoder().decode([SanityProjectResponse].self, from: data)
            projects = decoded.map { $0.toProject() }
                .sorted { ($0.isActive ? 0 : 1, $0.displayName) < ($1.isActive ? 0 : 1, $1.displayName) }

            isLoading = false
        } catch let sanityError as SanityError {
            isLoading = false
            error = sanityError.localizedDescription
        } catch {
            isLoading = false
            self.error = error.localizedDescription
        }
    }
}

// MARK: - API Response Model

private struct SanityProjectResponse: Codable {
    let id: String
    let displayName: String?
    let studioHost: String?
    let organizationId: String?
    let members: [MemberResponse]?

    struct MemberResponse: Codable {
        let id: String
        let role: String?
    }

    func toProject() -> SanityProject {
        SanityProject(
            id: id,
            displayName: displayName ?? id,
            studioHost: studioHost,
            organizationId: organizationId,
            members: members?.map { SanityProject.Member(id: $0.id, role: $0.role) }
        )
    }
}

// MARK: - Errors

enum SanityError: LocalizedError {
    case invalidResponse
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from Sanity API."
        case .httpError(let code):
            switch code {
            case 401:
                return "Unauthorized. Check your API token in Settings."
            case 403:
                return "Forbidden. Your token may lack project access."
            case 429:
                return "Rate limited. Please try again in a moment."
            default:
                return "HTTP error \(code) from Sanity API."
            }
        }
    }
}
