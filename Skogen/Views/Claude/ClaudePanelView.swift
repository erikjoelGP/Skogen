import SwiftUI

struct ClaudePanelView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var claudeService: ClaudeService
    @EnvironmentObject var credentialsService: CredentialsService
    @State private var prompt = ""
    @State private var showHistory = false

    var body: some View {
        HStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                panelHeader
                Divider()

                if appState.selectedProject == nil {
                    noProjectView
                } else if !claudeService.isAvailable {
                    claudeNotInstalledView
                } else {
                    outputArea
                    Divider()
                    inputArea
                }
            }
            .frame(width: 400)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.2), radius: 20, x: -5)
            .padding(8)
        }
        .onAppear {
            claudeService.checkAvailability()
        }
    }

    private var panelHeader: some View {
        HStack {
            Image(systemName: "sparkles")
                .foregroundStyle(.purple.gradient)

            Text("Claude")
                .font(.headline)

            Spacer()

            if let project = appState.selectedProject {
                Text(project.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.quaternary, in: Capsule())
            }

            Button {
                showHistory.toggle()
            } label: {
                Image(systemName: "clock.arrow.circlepath")
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showHistory) {
                historyPopover
            }

            Button {
                withAnimation(.spring(duration: 0.3)) {
                    appState.showClaudePanel = false
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
    }

    private var outputArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                if claudeService.output.isEmpty && !claudeService.isRunning {
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.title)
                            .foregroundStyle(.tertiary)

                        Text("Ask Claude anything about your project")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 200)
                } else {
                    Text(claudeService.output)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .id("output-bottom")
                }
            }
            .onChange(of: claudeService.output) {
                withAnimation {
                    proxy.scrollTo("output-bottom", anchor: .bottom)
                }
            }
        }
    }

    private var inputArea: some View {
        HStack(spacing: 8) {
            TextField("Ask Claude…", text: $prompt, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(1...5)
                .onSubmit {
                    submitPrompt()
                }

            if claudeService.isRunning {
                Button {
                    claudeService.stop()
                } label: {
                    Image(systemName: "stop.circle.fill")
                        .foregroundStyle(.red)
                        .font(.title3)
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    submitPrompt()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .foregroundStyle(.purple)
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .disabled(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(12)
    }

    private var noProjectView: some View {
        VStack(spacing: 12) {
            Image(systemName: "sidebar.left")
                .font(.title)
                .foregroundStyle(.tertiary)

            Text("Select a project first")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("Choose a project from the sidebar to give Claude context.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var claudeNotInstalledView: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title)
                .foregroundStyle(.orange)

            Text("Claude CLI not found")
                .font(.headline)

            Text("Install Claude Code to use the AI assistant.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Link("Install Claude Code", destination: URL(string: "https://docs.anthropic.com/en/docs/claude-code")!)
                .font(.caption)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var historyPopover: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Recent Prompts")
                .font(.headline)
                .padding(12)

            Divider()

            if claudeService.promptHistory.isEmpty {
                Text("No history yet")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(12)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(claudeService.promptHistory.reversed(), id: \.self) { item in
                            Button {
                                prompt = item
                                showHistory = false
                            } label: {
                                Text(item)
                                    .font(.caption)
                                    .lineLimit(2)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(8)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }
            }
        }
        .frame(width: 280, height: 200)
    }

    private func submitPrompt() {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        claudeService.execute(
            prompt: trimmed,
            project: appState.selectedProject,
            token: credentialsService.token ?? ""
        )
        prompt = ""
    }
}
