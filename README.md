# UI Kit App

Design System Studio is available as both a browser-based UI kit and a native SwiftUI app for iOS and macOS.

## Build the native app

Open `DesignSystemStudio.xcodeproj` in Xcode 15 or later, select the **UI Kit iOS** or **UI Kit macOS** scheme, choose an iOS simulator/device or a Mac destination, and build or run.

The native app uses a shared SwiftUI codebase and has no third-party dependencies. Some pages are local previews; demo authentication and forms do not send or store submissions.

The **Build SwiftUI apps** GitHub Actions workflow builds both schemes on pull requests to `main`, pushes to `main`, and on manual runs.

## Run the web app

Requires Node.js 22 or later:

```sh
npm install
npm start
```

Then open `http://localhost:8080`.
