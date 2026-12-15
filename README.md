# Click2Clipboard

**Version 1.1**

A small macOS app for click-to-copy snippet files. Open a text file, click a block, and paste it into any other window.

It is built for presenter notes, command cheat sheets, and any list of text you want on the clipboard without selecting and copying by hand.

## Requirements

- macOS 14 or later
- [Xcode Command Line Tools](https://developer.apple.com/xcode/resources/) (`xcode-select --install`)

## Build and run

```bash
cd Click2Clipboard
./build.sh
open Click2Clipboard.app
```

The built app is ad-hoc signed so you can run it locally. If macOS blocks it, open **System Settings → Privacy & Security** and allow the app, or right-click the app and choose **Open**.

## How to use

1. Launch Click2Clipboard.
2. Click **Open File** (or press **⌘O**) and choose a UTF-8 text file.
3. Click any snippet. The copyable lines are copied to the clipboard. A description line, when present, stays on screen and is not copied.
4. Password entries stay masked with `*` until you click the eye icon. Copy still pastes the real value.
5. Paste into Terminal, slides, chat, or any other app.

Other controls:

| Action | How |
| --- | --- |
| Reload the current file | **Reload** or **⌘R** |
| Filter snippets | Type in the search field |
| Keep the window above other apps | **Always on top** (on by default) |

The last file you opened is remembered and loaded again the next time you start the app.

## Snippet file format

Separate snippets with a line of at least ten `#` characters:

```text
# Info - List files in the current directory
ls -la
###########################################################
pwd
###########################################################
# Info - Print a greeting
echo "Hello from Click2Clipboard"
###########################################################
# Info - Demo login password for staging
# Password
S3cret-Demo-Pass!
###########################################################
This is a longer snippet.
It can span multiple lines.
Clicking it copies the whole block.
```

Rules:

- A separator is a line that contains only `#` (after trimming spaces) and is at least 10 characters long.
- Everything between separators is one snippet, including blank lines inside the block.
- A line that starts with `# Info - ` is a description. It is shown above the snippet and is not copied.
- A line that is exactly `# Password` (or `# Password` followed by spaces) marks the snippet as a password. The value is hidden with `*` in the app, and an eye button reveals it. Clicking still copies the real password.
- Descriptions are optional. Snippets without one still copy as before.
- More than one `# Info - ` line in the same block is shown together, still excluded from the clipboard.
- Password values are not matched by the filter/search box; their `# Info -` text still is.
- Leading and trailing whitespace around each snippet is stripped.
- Empty snippets are ignored.

`sample-snippets.txt` in this repo is a ready-to-open example.

## Project layout

```text
Click2Clipboard/
├── Sources/
│   ├── App.swift             # SwiftUI app entry
│   ├── ContentView.swift     # window, list, and click-to-copy UI
│   └── SnippetStore.swift    # file loading, splitting, clipboard
├── Info.plist
├── build.sh                  # compiles and packages the .app
├── sample-snippets.txt
└── README.md
```

## License

Use and modify this project as you like.
