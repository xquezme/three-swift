import Foundation

@main
enum AppIconsEntry {
    @MainActor
    static func main() async {
        let arguments = Array(CommandLine.arguments.dropFirst())
        let output = arguments.first ?? "Examples/AppIcons"
        do {
            try await AppIconRenderer.generateAll(to: URL(fileURLWithPath: output))
        } catch {
            fputs("Icon render failed: \(error)\n", stderr)
            exit(1)
        }
    }
}
