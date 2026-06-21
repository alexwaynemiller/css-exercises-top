# Screening Room

A cinematic iOS app for tracking your movie shelf — built with SwiftUI, SwiftData, and WidgetKit.

## Features

- **Search** any movie via the TMDB API
- **Shelf** — add movies with a status: Watched, Watching, or Want to Watch
- **Grid view** — browse your shelf as a grid of movie posters, filterable by status
- **Share** — export your shelf as a high-resolution image for Instagram, Stories, etc.
- **Home screen widget** — medium and large sizes showing your latest posters (live-updating via App Group)

---

## Project Setup in Xcode

### 1. Clone / open

Open `ScreeningRoom/` as the root in Xcode 15+.

### 2. Create the Xcode project

Create a new **iOS App** project:

| Setting | Value |
|---|---|
| Product Name | `ScreeningRoom` |
| Bundle ID | `com.yourcompany.screeningroom` |
| Interface | SwiftUI |
| Language | Swift |
| Storage | SwiftData |

Add all files from `ScreeningRoom/ScreeningRoom/` to the main target and all files from `ScreeningRoom/ScreeningRoomWidget/` to the widget extension target.

### 3. Add the Widget Extension target

**File → New → Target → Widget Extension**

- Product Name: `ScreeningRoomWidget`
- Include Configuration App Intent: **No**

In the widget target's `Build Settings`, set the same **Team** and **Bundle ID prefix** as the main app (`com.yourcompany.screeningroom.widget`).

### 4. Configure the App Group

Both targets must share an App Group so the widget can read shelf data.

1. Select the main app target → **Signing & Capabilities** → **+ Capability → App Groups**
2. Add group: `group.com.yourcompany.screeningroom`
3. Repeat for the widget extension target — add the **same** group identifier.
4. Update `Config.swift` if you use a different identifier:

```swift
static let appGroupIdentifier = "group.com.yourcompany.screeningroom"
```

### 5. Add your TMDB API key

1. Get a free key at <https://www.themoviedb.org/settings/api>
2. Open `Config.swift` and replace the placeholder:

```swift
static let tmdbAPIKey = "YOUR_API_KEY_HERE"
```

### 6. Build & Run

Select an iPhone simulator running iOS 17+ and press **Run** (`⌘R`).

---

## File Map

```
ScreeningRoom/
├── ScreeningRoom/                    ← Main app target
│   ├── ScreeningRoomApp.swift        App entry point + SwiftData container
│   ├── Config.swift                  API key + App Group ID
│   ├── Theme.swift                   Colors, fonts, constants
│   ├── Models/
│   │   ├── ShelfMovie.swift          SwiftData @Model
│   │   ├── TMDBModels.swift          TMDB API response structs
│   │   └── ShelfStatus.swift         Watched / Watching / Want to Watch enum
│   ├── Services/
│   │   ├── TMDBService.swift         Async TMDB search
│   │   └── SharedDataService.swift   App Group → UserDefaults bridge
│   ├── Views/
│   │   ├── ContentView.swift         TabView root
│   │   ├── SearchView.swift          Movie search + results list
│   │   ├── ShelfView.swift           Poster grid + filter bar + share
│   │   ├── MovieDetailView.swift     Add/edit/remove sheet (from search)
│   │   └── Components/
│   │       ├── PosterView.swift      AsyncImage poster with skeleton
│   │       └── StatusBadge.swift     Capsule badge + picker
│   └── Utilities/
│       └── ShelfImageRenderer.swift  Renders shelf → UIImage (grid & strip)
│
└── ScreeningRoomWidget/              ← Widget extension target
    ├── ScreeningRoomWidget.swift     @main Widget entry
    ├── ScreeningRoomWidgetEntry.swift TimelineEntry
    ├── ScreeningRoomWidgetProvider.swift TimelineProvider
    └── ScreeningRoomWidgetView.swift Medium + Large widget views
```

---

## Design System

| Token | Value |
|---|---|
| Background | `#0D0D0D` |
| Surface | `#1A1A1A` |
| Amber accent | `rgb(245, 166, 35)` |
| Text primary | White |
| Text secondary | `60%` white |

All colours are defined in `Theme.swift`.

---

## Sharing

Tap the share button (↑) on the Shelf tab to export your shelf as a 1080×1080 image. The renderer (`ShelfImageRenderer.swift`) downloads posters synchronously — call it off the main thread for large shelves.

Two render styles are available:

- `.grid` — square 1080×1080, up to 9 posters (Instagram post)
- `.strip` — tall 1080×1920, up to 6 posters (Stories)

Call from your own code:

```swift
let image = ShelfImageRenderer.render(movies: myMovies, style: .strip)
```

---

## Requirements

- iOS 17+
- Xcode 15+
- Free TMDB API key
