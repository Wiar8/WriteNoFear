# WriteNoFear

Select a sentence on your Mac and choose **Services → Fix Grammar**. WriteNoFear sends the selection to Gemini and puts the correction back where you were writing.

For example, you could select “She write every day.” and get “She writes every day.” The exact wording can vary.

## Before you try it

Use sample text. The current code prints the selected text and the correction to the console. Keep private messages, work documents and other sensitive text out of it.

## Run from Xcode

1. Open `WriteNoFear.xcodeproj` in Xcode. The project targets macOS 15.5.
2. Build and run the app. Open **Settings** and configure Gemini using your own account. Provider usage limits and charges may apply.
3. In an app that supports macOS text services, select a sentence, right-click it and choose **Services → Fix Grammar**.
4. Read the replacement before sending or saving your text.

If the service is missing, check **System Settings → Keyboard → Keyboard Shortcuts → Services**. The menu also depends on the app and the selected text.

## How it works

[ServiceProvider.swift](WriteNoFear/ServiceProvider.swift) reads the selection from the Services pasteboard. It waits up to ten seconds for a correction. On a timeout or service error, it tries a small set of local replacements, which may leave the text unchanged.

The [main window](WriteNoFear/ContentView.swift) and [settings](WriteNoFear/SettingsView.swift) use SwiftUI.

## License

[MIT](LICENSE)
