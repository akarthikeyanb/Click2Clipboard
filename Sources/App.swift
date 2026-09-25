import SwiftUI

@main
struct Click2ClipboardApp: App {
    @StateObject private var store = SnippetStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 520, height: 680)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open File…") {
                    store.openFile()
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("Reload File") {
                    store.reload()
                }
                .keyboardShortcut("r", modifiers: .command)
            }
        }
    }
}
