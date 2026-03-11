import Foundation
import SwiftUI

@MainActor
final class ClaudeService: ObservableObject {
    @Published var isAvailable = false
    @Published var isRunning = false
    @Published var output = ""
    @Published var promptHistory: [String] = []
    @Published var claudePath: String?

    private var currentProcess: Process?
    private var outputPipe: Pipe?

    func checkAvailability() {
        Task.detached { [weak self] in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            process.arguments = ["which", "claude"]

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = FileHandle.nullDevice

            do {
                try process.run()
                process.waitUntilExit()

                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let path = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)

                await MainActor.run {
                    self?.isAvailable = process.terminationStatus == 0
                    self?.claudePath = path
                }
            } catch {
                await MainActor.run {
                    self?.isAvailable = false
                }
            }
        }
    }

    func execute(prompt: String, project: SanityProject?, token: String) {
        guard !isRunning else { return }

        let systemContext = buildContext(project: project)
        let fullPrompt = "\(systemContext)\n\(prompt)"

        isRunning = true
        output = ""
        promptHistory.append(prompt)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["claude", "--print", "--no-color", fullPrompt]

        var environment = ProcessInfo.processInfo.environment
        environment["SANITY_TOKEN"] = token
        process.environment = environment

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        self.outputPipe = pipe
        self.currentProcess = process

        pipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty, let text = String(data: data, encoding: .utf8) else { return }
            Task { @MainActor [weak self] in
                self?.output += text
            }
        }

        Task.detached { [weak self] in
            do {
                try process.run()
                process.waitUntilExit()
            } catch {
                await MainActor.run {
                    self?.output += "\n[Error: \(error.localizedDescription)]"
                }
            }

            await MainActor.run {
                self?.isRunning = false
                self?.currentProcess = nil
                pipe.fileHandleForReading.readabilityHandler = nil
            }
        }
    }

    func stop() {
        currentProcess?.terminate()
        isRunning = false
    }

    private func buildContext(project: SanityProject?) -> String {
        guard let project = project else {
            return "No project is currently selected."
        }

        var context = """
        You have access to the Sanity Content Lake API.
        Current project: \(project.displayName) (id: \(project.id))
        Sanity token is available as environment variable SANITY_TOKEN.
        """

        if let studioURL = project.studioURL {
            context += "\nStudio URL: \(studioURL.absoluteString)"
        }

        context += "\n\nThe user's instruction follows:\n"
        return context
    }
}
