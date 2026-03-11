import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var credentialsService: CredentialsService
    @EnvironmentObject var appState: AppState
    @State private var sanityToken = ""
    @State private var customStudioURL = ""
    @State private var showSaved = false

    var body: some View {
        TabView {
            credentialsTab
                .tabItem {
                    Label("Credentials", systemImage: "key")
                }

            studiosTab
                .tabItem {
                    Label("Studios", systemImage: "globe")
                }
        }
        .frame(width: 480, height: 280)
        .onAppear {
            sanityToken = credentialsService.token ?? ""
        }
    }

    private var credentialsTab: some View {
        Form {
            Section {
                SecureField("Sanity API Token", text: $sanityToken)
                    .textFieldStyle(.roundedBorder)

                HStack(spacing: 4) {
                    Text("Generate a token at")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Link("sanity.io/manage", destination: URL(string: "https://www.sanity.io/manage")!)
                        .font(.caption)
                }
            } header: {
                Text("Sanity API Token")
            }

            HStack {
                Button("Save") {
                    let trimmed = sanityToken.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    credentialsService.saveToken(trimmed)
                    showSaved = true
                    Task {
                        try? await Task.sleep(for: .seconds(2))
                        showSaved = false
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(sanityToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                if showSaved {
                    Label("Saved", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                        .transition(.opacity)
                }

                Spacer()

                Button("Remove Token", role: .destructive) {
                    credentialsService.deleteToken()
                    sanityToken = ""
                }
            }
        }
        .padding()
    }

    private var studiosTab: some View {
        Form {
            Section {
                TextField("http://localhost:3333", text: $customStudioURL)
                    .textFieldStyle(.roundedBorder)

                Text("Add a local development studio URL. This will appear in your sidebar.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Custom Studio URL")
            }

            Button("Add Studio") {
                // Custom studio support - future enhancement
            }
            .disabled(customStudioURL.isEmpty)
        }
        .padding()
    }
}
