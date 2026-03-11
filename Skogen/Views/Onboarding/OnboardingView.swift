import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var credentialsService: CredentialsService
    @State private var sanityToken = ""
    @State private var isAnimating = false

    private var isValid: Bool {
        !sanityToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 32) {
                // Logo
                VStack(spacing: 12) {
                    Image(systemName: "tree.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.green.gradient)
                        .scaleEffect(isAnimating ? 1.0 : 0.8)
                        .opacity(isAnimating ? 1.0 : 0)

                    Text("Skogen")
                        .font(.system(size: 36, weight: .bold, design: .rounded))

                    Text("Your Sanity Studios, one native app.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                // Token input
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sanity API Token")
                        .font(.headline)

                    SecureField("Paste your token here…", text: $sanityToken)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 420)

                    HStack(spacing: 4) {
                        Text("Generate a token at")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Link("sanity.io/manage", destination: URL(string: "https://www.sanity.io/manage")!)
                            .font(.caption)
                    }
                }

                // Continue button
                Button {
                    let trimmed = sanityToken.trimmingCharacters(in: .whitespacesAndNewlines)
                    credentialsService.saveToken(trimmed)
                } label: {
                    Text("Get Started")
                        .font(.headline)
                        .frame(width: 200)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!isValid)
            }
            .padding(48)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                isAnimating = true
            }
        }
    }
}
