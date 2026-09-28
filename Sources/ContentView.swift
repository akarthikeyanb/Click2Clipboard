import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: SnippetStore

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if store.snippets.isEmpty {
                emptyState
            } else {
                snippetList
            }
            Divider()
            footer
        }
        .frame(minWidth: 420, minHeight: 480)
        .onAppear {
            store.applyWindowLevel()
        }
        .alert("Could not open file", isPresented: Binding(
            get: { store.errorMessage != nil },
            set: { if !$0 { store.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Button(action: store.openFile) {
                    Label("Open File", systemImage: "folder")
                }
                Button(action: store.reload) {
                    Label("Reload", systemImage: "arrow.clockwise")
                }
                .disabled(store.fileURL == nil)

                Spacer()

                Toggle(isOn: Binding(
                    get: { store.alwaysOnTop },
                    set: { _ in store.toggleAlwaysOnTop() }
                )) {
                    Text("Always on top")
                }
                .toggleStyle(.checkbox)
            }

            if let name = store.fileURL?.lastPathComponent {
                Text(name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            TextField("Filter snippets", text: $store.searchText)
                .textFieldStyle(.roundedBorder)
        }
        .padding(12)
    }

    private var snippetList: some View {
        List(store.filteredSnippets) { snippet in
            Button {
                store.copy(snippet)
            } label: {
                SnippetRow(snippet: snippet, isCopied: store.copiedID == snippet.id)
            }
            .buttonStyle(.plain)
            .listRowInsets(EdgeInsets(top: 6, leading: 8, bottom: 6, trailing: 8))
        }
        .listStyle(.inset)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("No snippets yet")
                .font(.headline)
            Text("Open a text file whose blocks are separated by a line of # characters. Click a block to copy it.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 320)
            Button("Open File…", action: store.openFile)
                .keyboardShortcut("o", modifiers: .command)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private var footer: some View {
        HStack {
            Text(store.status)
                .lineLimit(1)
            Spacer()
            Text("Click a snippet to copy")
                .foregroundStyle(.secondary)
        }
        .font(.caption)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}

struct SnippetRow: View {
    let snippet: Snippet
    let isCopied: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(snippet.id)")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .trailing)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                if let info = snippet.info, !info.isEmpty {
                    Label(info, systemImage: "info.circle")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
                Text(snippet.title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                if !snippet.preview.isEmpty {
                    Text(snippet.preview)
                        .font(.callout.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                        .multilineTextAlignment(.leading)
                }
            }

            Spacer(minLength: 8)

            Text(isCopied ? "Copied" : "Copy")
                .font(.caption.weight(.semibold))
                .foregroundStyle(isCopied ? Color.white : Color.accentColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(isCopied ? Color.green : Color.accentColor.opacity(0.12))
                )
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isCopied ? Color.green.opacity(0.12) : Color(nsColor: .controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(isCopied ? Color.green.opacity(0.5) : Color.primary.opacity(0.08))
        )
        .contentShape(Rectangle())
    }
}
