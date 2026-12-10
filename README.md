# Shelfie

Shelfie is an iOS app for keeping a personal log of films, TV series, books, and games. Track what you have completed, what you are currently working through, and what you want to experience next. Entries can be grouped by source and reviewed through date-based statistics.

> **Language:** The app is currently available only in Polish.

## Features

- **Three status lists:** Completed, In Progress, and Planned.
- **Four media types:** Movies, TV series, books, and games.
- **Entry details:** title, media type, status, completion month and year, and an optional source.
- **Search and filters:** search by title or source; filter by media type and source. The Completed list also supports year and month filters. Filter chips make active filters visible and removable.
- **Organized history:** completed items are grouped by completion period.
- **Statistics:** review completed items by year and month, with breakdowns by media type and source.
- **Source management:** create and rename sources, archive and restore them, and see how many entries use each source. Archiving keeps historical entries and statistics intact.
- **Bulk deletion:** remove entries matching selected criteria.
- **JSON backup and restore:** export the collection and sources to a JSON file and import a backup. Import skips duplicate entries.
- **Local persistence:** data is stored on the device using SwiftData. iCloud synchronization is not enabled yet.
- **Default sources:** a set of common streaming, reading, and gaming sources is added on first launch when the database has no sources.

## Requirements

- iOS 17.0 or later
- Xcode 16.0 or later
- Swift 5

## Build and run

Open `Shelfie.xcodeproj` in Xcode, select the `Shelfie` scheme, choose an iOS simulator or device, and run the app.

The project is also configured with [XcodeGen](https://github.com/yonaskolb/XcodeGen). If XcodeGen is installed, regenerate the Xcode project after changing `project.yml` with:

```sh
xcodegen generate
```

## Data and backups

The app keeps its database locally on the device. To move data to another device, open the **Sources** tab, export a JSON backup, and save or transfer the file. On the other device, use **Import Backup** from the same tab. Import merges data: sources are matched by name, and duplicate entries are skipped based on title, media type, year, month, and source.

## Project structure

```text
Shelfie/
├── Models/       SwiftData models and filtering/status types
├── Views/        SwiftUI screens and reusable components
├── Support/      Backup, seed data, and formatting helpers
└── Assets.xcassets/
project.yml       XcodeGen project configuration
```

## Technology

- Swift and SwiftUI
- SwiftData for on-device persistence
- XcodeGen project configuration
