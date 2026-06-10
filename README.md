# MatchMate — Matrimonial Card Interface (iOS)

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16%2B-blue?logo=apple" />
  <img src="https://img.shields.io/badge/Swift-5.9-orange?logo=swift" />
  <img src="https://img.shields.io/badge/SwiftUI-5.0-purple" />
  <img src="https://img.shields.io/badge/Architecture-MVVM-green" />
  <img src="https://img.shields.io/badge/Database-Core%20Data-lightblue" />
</p>

---

## 📱 Overview

**MatchMate** is a matrimonial profile-browsing iOS app inspired by Shaadi.com. It fetches user profiles from the [randomuser.me](https://randomuser.me) API, displays them as premium SwiftUI cards, and allows users to **Accept** or **Decline** each match — with full **offline persistence** via Core Data.

---

## ✨ Features

| Feature | Details |
|---|---|
| **Live Profile Feed** | Fetches 10 profiles from randomuser.me API |
| **Accept / Decline** | Tap buttons or **swipe right/left** on a card |
| **Persistent Storage** | Decisions saved in Core Data, survive app restarts |
| **Offline Mode** | Cached profiles shown with an offline banner |
| **Auto-Sync** | Pending status changes sync when connectivity returns |
| **Filter Tabs** | View All / Accepted / Declined profiles |
| **Stats Bar** | Live counters for total, accepted, declined, pending |
| **Pull to Refresh** | Swipe down to fetch fresh profiles |
| **Skeleton Loading** | Shimmer cards while data loads |
| **Haptic Feedback** | Tactile response on Accept/Decline |
| **Dark Mode** | Fully adaptive color system |

---

## 🏗️ Architecture: MVVM + Combine

```
┌─────────────────────────────────────────────────────────────┐
│                        SwiftUI Views                         │
│  MatchListView  ──  MatchCardView  ──  StatusBadgeView       │
└──────────────────────────┬──────────────────────────────────┘
                           │ @StateObject / @ObservedObject
┌──────────────────────────▼──────────────────────────────────┐
│                   MatchListViewModel                         │
│   Combine publishers · accept() · decline() · filter        │
└────────────┬─────────────────────────┬──────────────────────┘
             │                         │
┌────────────▼──────────┐  ┌───────────▼──────────────────────┐
│      APIService        │  │       CoreDataManager            │
│  URLSession + Combine  │  │  upsert · fetch · updateStatus   │
└────────────┬───────────┘  └──────────────────────────────────┘
             │
┌────────────▼──────────┐
│    NetworkMonitor      │
│   NWPathMonitor        │
│   @Published isOnline  │
└───────────────────────┘
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **UI Framework** | SwiftUI 5.0 |
| **Architecture** | MVVM + Combine |
| **Networking** | URLSession + Combine publishers |
| **Image Loading** | AsyncImage (URLCache + memory cache) |
| **Local Database** | Core Data (NSPersistentContainer) |
| **Connectivity** | Network.framework (NWPathMonitor) |
| **Reactive Layer** | Combine (AnyCancellable, @Published) |
| **Haptics** | UIImpactFeedbackGenerator |

> **Note on SDWebImage:** The project uses `AsyncImage` + `URLCache` for image loading. SDWebImage can be added via SPM (`SDWebImageSwiftUI`) and swapped in for `AsyncImage` if more advanced disk-caching is required — the architecture is designed to support this swap with minimal changes.

---

## 📁 Project Structure

```
MatchMate/
├── App/
│   └── MatchMateApp.swift          # @main entry point
├── Models/
│   ├── UserProfile.swift           # Codable API models
│   └── MatchStatus.swift           # Enum: pending/accepted/declined
├── CoreData/
│   ├── MatchMate.xcdatamodeld      # Entity schema
│   ├── MatchProfile+CoreData.swift # NSManagedObject subclass
│   └── CoreDataManager.swift       # CRUD + sync operations
├── Network/
│   ├── APIService.swift            # URLSession + Combine
│   └── NetworkMonitor.swift        # NWPathMonitor connectivity
├── ViewModels/
│   └── MatchListViewModel.swift    # Core business logic
├── Views/
│   ├── MatchListView.swift         # Main screen
│   ├── MatchCardView.swift         # Profile card component
│   ├── StatusBadgeView.swift       # Accepted/Declined badge
│   └── EmptyStateView.swift        # Offline / no-data state
└── Utilities/
    └── Extensions/
        ├── Color+Theme.swift       # Brand color palette
        └── View+CardStyle.swift    # Button & card modifiers
```

---

## 🚀 Setup & Run

### Prerequisites
- **Xcode 15+**
- **iOS 16.0+** simulator or device
- **macOS 14 (Sonoma)** or later recommended

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/MatchMate.git
   cd MatchMate
   ```

2. **Open in Xcode**
   ```bash
   open MatchMate.xcodeproj
   ```

3. **Create the Xcode project** (if `.xcodeproj` not included):
   - File → New → Project → iOS → App
   - Product Name: `MatchMate`, Interface: SwiftUI, Language: Swift
   - Check **"Use Core Data"**
   - Copy all source files from this repo into the appropriate Xcode groups

4. **Add Core Data Model**
   - If starting fresh, create `MatchMate.xcdatamodeld` and add the `MatchProfile` entity with attributes from `CoreData/MatchMate.xcdatamodeld/MatchMate.xcdatamodel/contents`

5. **Build & Run** — No API keys required. The app uses the free `randomuser.me` public API.

---

## 📡 API

- **Endpoint:** `https://randomuser.me/api/?results=10`
- **Auth:** None
- **Rate Limit:** None (public API)

---

## 🗄️ Core Data Schema

| Attribute | Type | Description |
|---|---|---|
| `uuid` | String | Unique identifier from API |
| `firstName` / `lastName` | String | Profile name |
| `age` | Integer 16 | Age from API |
| `city` / `state` / `country` | String | Location fields |
| `email` / `phone` | String | Contact info |
| `gender` | String | `"male"` or `"female"` |
| `thumbnailURL` / `largeImageURL` | String | Image URLs |
| `status` | String | `"pending"` / `"accepted"` / `"declined"` |
| `fetchedAt` | Date | Timestamp for cache management |
| `syncPending` | Boolean | `true` if status changed offline |

---

## 📶 Offline Mode

1. On first launch (online): profiles are fetched and stored in Core Data
2. On subsequent launches (offline): profiles are loaded directly from Core Data
3. Accept/Decline works offline — changes stored with `syncPending = true`
4. When internet returns: `NetworkMonitor` triggers sync of pending changes

---

## 📸 Screenshots

| Match List | Card (Pending) | Card (Accepted) | Offline Mode |
|---|---|---|---|
| *(add screenshot)* | *(add screenshot)* | *(add screenshot)* | *(add screenshot)* |

---

## 🤝 Contributing

This project was built as a technical assignment. Fork, improve, and open PRs!

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.
