import AppKit
import Combine
import Foundation
import UniformTypeIdentifiers

struct Snippet: Identifiable, Hashable {
    let id: Int
    let text: String
    let info: String?

    var title: String {
        let first = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
        return first.isEmpty ? "Snippet \(id)" : first
    }

    var preview: String {
        let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map(String.init)
        guard lines.count > 1 else { return "" }
        return lines.dropFirst().joined(separator: "\n")
    }
}

@MainActor
final class SnippetStore: ObservableObject {
    @Published var snippets: [Snippet] = []
    @Published var fileURL: URL?
    @Published var searchText = ""
    @Published var status = "Open a text file to get started"
    @Published var copiedID: Int?
    @Published var alwaysOnTop = true
    @Published var errorMessage: String?

    private var copiedReset: DispatchWorkItem?
    private let lastFileKey = "Click2Clipboard.lastFilePath"

    var filteredSnippets: [Snippet] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return snippets }
        return snippets.filter {
            $0.text.localizedCaseInsensitiveContains(query)
                || ($0.info?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    init() {
        if let path = UserDefaults.standard.string(forKey: lastFileKey) {
            let url = URL(fileURLWithPath: path)
            if FileManager.default.isReadableFile(atPath: path) {
                load(url: url)
            }
        }
        applyWindowLevel()
    }

    func openFile() {
        let panel = NSOpenPanel()
        panel.title = "Open snippet file"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.plainText, .utf8PlainText, .text]
        panel.allowsOtherFileTypes = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        load(url: url)
    }

    func reload() {
        guard let fileURL else {
            status = "No file loaded"
            return
        }
        load(url: fileURL)
    }

    func load(url: URL) {
        do {
            let text = try String(contentsOf: url, encoding: .utf8)
            let parts = Self.splitSnippets(text)
            snippets = parts.enumerated().map {
                Snippet(id: $0.offset + 1, text: $0.element.text, info: $0.element.info)
            }
            fileURL = url
            UserDefaults.standard.set(url.path, forKey: lastFileKey)
            errorMessage = nil
            status = "\(snippets.count) snippet\(snippets.count == 1 ? "" : "s") from \(url.lastPathComponent)"
        } catch {
            errorMessage = error.localizedDescription
            status = "Could not read file"
        }
    }

    func copy(_ snippet: Snippet) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(snippet.text, forType: .string)
        copiedID = snippet.id
        status = "Copied snippet \(snippet.id)"

        copiedReset?.cancel()
        let work = DispatchWorkItem { [weak self] in
            if self?.copiedID == snippet.id {
                self?.copiedID = nil
            }
        }
        copiedReset = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4, execute: work)
    }

    func toggleAlwaysOnTop() {
        alwaysOnTop.toggle()
        applyWindowLevel()
    }

    func applyWindowLevel() {
        for window in NSApp.windows {
            window.level = alwaysOnTop ? .floating : .normal
            window.collectionBehavior.insert(.fullScreenAuxiliary)
        }
    }

    struct ParsedSnippet {
        let text: String
        let info: String?
    }

    static let infoMarker = "# Info -"

    static func splitSnippets(_ text: String) -> [ParsedSnippet] {
        var current: [String] = []
        var result: [ParsedSnippet] = []

        func flush() {
            if let parsed = parseBlock(current) {
                result.append(parsed)
            }
            current.removeAll(keepingCapacity: true)
        }

        for line in text.components(separatedBy: .newlines) {
            if isSeparator(line) {
                flush()
            } else {
                current.append(line)
            }
        }
        flush()
        return result
    }

    static func parseBlock(_ lines: [String]) -> ParsedSnippet? {
        var descriptions: [String] = []
        var body: [String] = []

        for line in lines {
            if let description = infoDescription(from: line) {
                if !description.isEmpty {
                    descriptions.append(description)
                }
            } else {
                body.append(line)
            }
        }

        let text = body.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        let info = descriptions.isEmpty ? nil : descriptions.joined(separator: "\n")
        return ParsedSnippet(text: text, info: info)
    }

    static func infoDescription(from line: String) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix(infoMarker) else { return nil }
        let remainder = trimmed.dropFirst(infoMarker.count)
        guard remainder.isEmpty || remainder.first?.isWhitespace == true else { return nil }
        return String(remainder).trimmingCharacters(in: .whitespaces)
    }

    static func isSeparator(_ line: String) -> Bool {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        return trimmed.count >= 10 && trimmed.allSatisfy { $0 == "#" }
    }
}
