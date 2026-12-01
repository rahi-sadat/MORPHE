<p align="center">
  <img src="MORPH%C4%92/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="MORPHĒ Logo" width="120" style="border-radius: 24px;" />
</p>

<h1 align="center">MORPHĒ</h1>

<p align="center">
  <strong>COLLECT · INSPIRE · CREATE</strong><br />
  <em>Ideas take shape.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-iOS-black?style=flat-square&logo=apple" alt="iOS" />
  <img src="https://img.shields.io/badge/SwiftUI-5.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=flat-square&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/API-Unsplash-111111?style=flat-square&logo=unsplash&logoColor=white" alt="Unsplash API" />
</p>

---

## Overview

**MORPHĒ** is a native iOS visual inspiration and discovery app built with **SwiftUI**, **Firebase (Authentication & Cloud Firestore)**, and the **Unsplash REST API**.

Browse a two-column Pinterest-style masonry feed of high-resolution photography, search by keyword or curated category chips, and — once signed in — inspect full photo details, download images to your Photos library, save favourites, and organize ideas into custom collections synced live with Cloud Firestore.

---

## Features & Access Rules

| Feature | Guest | Logged In |
|---|:---:|:---:|
| Browse two-column visual feed (infinite scroll + pull-to-refresh) | ✅ | ✅ |
| Search by keyword & filter with category chips | ✅ | ✅ |
| View full photo details & photographer attribution | 🔒 Login sheet | ✅ |
| Download high-resolution photo to iOS Photos | 🔒 | ✅ |
| Save / unsave favourite photos | 🔒 | ✅ |
| Create, edit, and delete Collections (full CRUD) | 🔒 Login prompt | ✅ |
| Profile stats & sign out | 🔒 Login prompt | ✅ |

---

## Tech Stack & SwiftUI Concepts

- **UI:** SwiftUI (`NavigationStack`, `TabView`, `LazyVStack`, `LazyVGrid`, `.sheet`, `.refreshable`, `.sensoryFeedback`, custom animations)
- **State Management:** `@State`, `@Binding`, `@StateObject`, `@ObservedObject`, `@EnvironmentObject`, `ObservableObject`, `@Published`
- **Networking:** `URLSession` (`async/await`), `URLComponents`, `Codable` & `CodingKeys` JSON decoding, pagination
- **Backend:** Firebase Authentication (Email/Password) & Cloud Firestore real-time snapshot listeners (`addSnapshotListener`)
- **Media:** Photo library saving via `UIImageWriteToSavedPhotosAlbum` + Unsplash download tracking

---

## Project Structure

```text
MORPHĒ/
├─ MorpheApp.swift              # App entry point, Firebase setup, splash transition
├─ App/
│  ├─ MainTabView.swift         # 4-tab shell (Discover, Saved, Collections, Profile)
│  └─ SplashView.swift          # Animated brand splash screen
├─ Models/
│  ├─ Photo.swift               # Codable Unsplash photo & search response models
│  └─ PhotoCollection.swift     # Firestore-backed collection model (@DocumentID)
├─ Services/
│  ├─ UnsplashAPI.swift         # REST client for feed, search, and download tracking
│  ├─ PhotoSaver.swift          # Full-res photo downloader & Photos album saver
│  └─ Secrets.swift             # (gitignored) Unsplash Access Key
├─ ViewModels/
│  ├─ AuthViewModel.swift       # Firebase Auth register / login / logout & listener
│  ├─ FeedViewModel.swift       # Discover feed, search, and infinite scroll state
│  └─ LibraryViewModel.swift    # Live Firestore sync for saved photos & collections CRUD
├─ Utilities/
│  └─ Theme.swift               # Brand palette, hex color initializer, field modifier
└─ Views/
   ├─ Components/               # MorpheLogo, SearchBar, PhotoCard, PhotoGrid, FeedStatusView
   ├─ Auth/                     # LoginView, LoginRequiredView
   ├─ Discover/                 # DiscoverView
   ├─ Detail/                   # PhotoDetailView, AddToCollectionSheet
   ├─ Saved/                    # SavedView
   ├─ Collections/              # CollectionsView, CollectionCard, CollectionDetailView, CollectionFormView
   └─ Profile/                  # ProfileView
```

---

## Firestore Data Model

```text
users/
└─ {uid}/
   ├─ saved/
   │  └─ {photoId}         # Encoded Photo + savedAt timestamp
   └─ collections/
      └─ {autoId}          # name, details, createdAt, photos: [Photo]
```

**Recommended Firestore Security Rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

---

## Getting Started

> Secret files (`Secrets.swift` and `GoogleService-Info.plist`) are excluded from version control via `.gitignore`.

1. **Clone the repository**
   ```bash
   git clone https://github.com/rahi-sadat/MORPHE.git
   cd MORPHE
   ```

2. **Add your Unsplash Access Key**
   - Create a free developer app at [unsplash.com/developers](https://unsplash.com/developers) and copy your **Access Key**.
   - Create `MORPHĒ/Services/Secrets.swift`:
     ```swift
     import Foundation

     enum Secrets {
         static let unsplashAccessKey = "YOUR_UNSPLASH_ACCESS_KEY"
     }
     ```

3. **Connect Firebase**
   - Create a Firebase project with **Authentication (Email/Password)** and **Cloud Firestore** enabled.
   - Download `GoogleService-Info.plist` and place it inside the `MORPHĒ/` source folder.

4. **Photo Library Permission**
   - In Xcode, under target **MORPHĒ ▸ Info**, ensure `Privacy - Photo Library Additions Usage Description` is set (e.g. *"MORPHĒ saves photos you download to your library."*).

5. **Build & Run**
   - Open `MORPHĒ.xcodeproj` in Xcode, select an **iPhone Simulator** or device, and press **⌘R**.

---

## Credits

- Photography powered by the [Unsplash API](https://unsplash.com/developers).
- Authentication & real-time cloud storage powered by [Firebase](https://firebase.google.com).
