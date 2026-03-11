import SwiftUI

struct DetailView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var credentialsService: CredentialsService
    @EnvironmentObject var claudeService: ClaudeService

    var body: some View {
        ZStack {
            if let project = appState.selectedProject {
                StudioWebView(project: project, token: credentialsService.token ?? "")
            } else {
                EmptyDetailView()
            }

            if appState.showClaudePanel {
                ClaudePanelView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
    }
}

struct EmptyDetailView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tree.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tertiary)

            Text("Select a project")
                .font(.title2)
                .foregroundStyle(.secondary)

            Text("Choose a Sanity Studio from the sidebar to get started.")
                .font(.body)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
