import SwiftUI

@MainActor
final class AppState: ObservableObject {
    @Published var selectedProject: SanityProject?
    @Published var showSettings = false
    @Published var showClaudePanel = false
    @Published var sidebarSearchText = ""
}
