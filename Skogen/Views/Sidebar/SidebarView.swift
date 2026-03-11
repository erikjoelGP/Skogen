import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var sanityService: SanityService

    private var filteredProjects: [SanityProject] {
        let projects = sanityService.projects
        if appState.sidebarSearchText.isEmpty {
            return projects
        }
        return projects.filter {
            $0.displayName.localizedCaseInsensitiveContains(appState.sidebarSearchText)
        }
    }

    private var groupedProjects: [(String, [SanityProject])] {
        let grouped = Dictionary(grouping: filteredProjects) { project in
            project.organizationId ?? "Personal"
        }
        return grouped.sorted { $0.key < $1.key }
    }

    var body: some View {
        VStack(spacing: 0) {
            searchField

            Group {
                if sanityService.isLoading {
                    loadingView
                } else if let error = sanityService.error {
                    errorView(error)
                } else if sanityService.projects.isEmpty {
                    emptyView
                } else {
                    projectList
                }
            }
        }
        .navigationSplitViewColumnWidth(min: 220, ideal: 260, max: 350)
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.tertiary)
            TextField("Search projects…", text: $appState.sidebarSearchText)
                .textFieldStyle(.plain)
        }
        .padding(8)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var projectList: some View {
        List(selection: $appState.selectedProject) {
            ForEach(groupedProjects, id: \.0) { orgId, projects in
                Section {
                    ForEach(projects) { project in
                        SidebarProjectRow(project: project)
                            .tag(project)
                    }
                } header: {
                    if groupedProjects.count > 1 {
                        Text(orgId == "Personal" ? "Personal" : "Organization")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listStyle(.sidebar)
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Loading projects…")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ error: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title)
                .foregroundStyle(.orange)

            Text("Failed to load projects")
                .font(.headline)

            Text(error)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Retry") {
                Task {
                    let token = CredentialsService().token ?? ""
                    await sanityService.fetchProjects(token: token)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "folder")
                .font(.title)
                .foregroundStyle(.tertiary)

            Text("No projects found")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("Make sure your Sanity token has access to at least one project.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
