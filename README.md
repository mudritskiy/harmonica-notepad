# 🎵 Harmonica Notepad

iOS app for storing, organizing, and composing harmonica tabs with musical note support.
Useful for learning play on harmonica.

## ✨ Features

-   **Song Library**  — Create, browse, and manage harmonica songs with title, key, and metadata
-   **Tab Editor**  — Compose melodies using hole numbers and bend notations (blow/draw/bend)
-   **Music Theory Integration**  — Note-aware input powered by the MusicTheory (cemolcay) library
-   **Harmonica Layout Visualizer**  — Interactive layout grid showing notes per hole, respecting key and tuning
-   **Configurable Layout**  — Lets users adjust harmonica type, key, and display preferences
-   **Persistent Storage**  — All songs and tabs saved locally via SwiftData
-   **Tab Navigation**  — Isolated per-tab navigation stacks with scoped routers
-   **Backup & Restore**  — Export everything to a `.hnbak` file (plain JSON), share it,
    and restore from Files, Mail or AirDrop

<table>
  <tr>
    <td><img src="images/screenshots/appstore-screenshot-1.png" width="200" alt="Search"></td>
    <td><img src="images/screenshots/appstore-screenshot-2.png" width="200" alt="Song Card"></td>
    <td><img src="images/screenshots/appstore-screenshot-3.png" width="200" alt="Melody Editor"></td>
    <td><img src="images/screenshots/appstore-screenshot-4.png" width="200" alt="Editor Setup"></td>
    <td><img src="images/screenshots/appstore-screenshot-5.png" width="200" alt="Lists"></td>
  </tr>
</table>

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI (iOS 26+) |
| State Management | `@Observable`, `@Environment`, `@Query` |
| Persistence | SwiftData |
| Music Theory | [MusicTheory by cemolcay](https://github.com/cemolcay/MusicTheory) |
| Navigation | Custom `Scope` + `NavigationStack` |
| Language | Swift 6 |

## 🏗 Architecture

Feature-first. A model or service lives in the feature that owns it; only cross-cutting code sits at the top level.
Xcode folders are synchronized with disk.

```
HarmonicaNotepad/
├── App/              Entry point, AppDelegate, ContentTabsView (tab container), ContentTab
│   └── Navigation/   AppNavigationModel, scoped routers, per-tab destinations
├── Features/
│   ├── Song/         Entities/ (HarmonicaSong) · Services/ · SongList/ · SongScreen/ · SongEdit/
│   ├── Melody/       Entities/ (Melody, MelodyNote, HarmonicaNote…) · Services/ (parser, player)
│   │                 MelodyEdit/ · NotesPresentation/
│   ├── SongsLists/   Entities/ · Services/ · list views
│   ├── Search/       Search tab
│   ├── Favorites/    Favorites tab (not implemented yet)
│   └── Settings/     Settings, Backup & Restore, Services/ (BackupService)
├── Persistence/      SwiftData container service
├── DesignSystem/     Colors, fonts, theme, modifiers, Components/ (shared SwiftUI views)
├── Common/           Extensions/, Helpers/, Constants, preview fixtures
└── Resources/        Assets, harmonica soundfont
```

## 📦 Dependencies

-   [MusicTheory](https://github.com/cemolcay/MusicTheory)  — Swift music theory library for note, scale, and chord representation

All other functionality uses native Apple frameworks only.

## 🗺 Roadmap

-   **Backup/restore merge** — compare a backup file against the current on-device
    state and merge (rather than fully replace) songs and lists on restore
-   **iCloud sync** — SwiftData + CloudKit (`ModelConfiguration(cloudKitDatabase:)`) so songs follow
    the user across devices. Prerequisites: drop `@Attribute(.unique)` from model ids (CloudKit has
    no unique constraints) and dedupe in code instead; give every stored property a default or make
    it optional; make relationships optional; decide how the custom store encryption coexists with
    CloudKit's. The `.hnbak` export stays as the user-held copy.

## 📄 License

Copyright (c) 2024–2026 Volodymyr Mudrytskyi. All rights reserved.

Source is visible for reference only; no permission is granted to use, copy, modify or distribute it.
See [LICENSE](LICENSE).