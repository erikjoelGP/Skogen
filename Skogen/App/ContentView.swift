import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var credentialsService: CredentialsService
    @StateObject private var sanityService = SanityService()
    @StateObject private var claudeService = ClaudeService()

    var body: some View {
        Group {
            if !credentialsService.hasCredentials {
                OnboardingView()
            } else {
                MainAppView()
                    .environmentObject(sanityService)
                    .environmentObject(claudeService)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: credentialsService.hasCredentials)
    }
}

struct MainAppView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var credentialsService: CredentialsService
    @EnvironmentObject var sanityService: SanityService
    @EnvironmentObject var claudeService: ClaudeService

    var body: some View {
        NavigationSplitView {
            SidebarView()
        } detail: {
            DetailView()
        }
        .toolbar {
            ToolbarItemGroup(placement: .automatic) {
                if let project = appState.selectedProject {
                    Text(project.displayName)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        appState.showClaudePanel.toggle()
                    }
                } label: {
                    Image(systemName: "sparkles")
                        .symbolRenderingMode(.hierarchical)
                }
                .keyboardShortcut("k", modifiers: .command)
                .help("Toggle Claude Panel (⌘K)")
            }
        }
        .task {
            await sanityService.fetchProjects(token: credentialsService.token ?? "")
        }
    }
}
