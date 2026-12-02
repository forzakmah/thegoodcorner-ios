## Architecture

The app follows an MVVM (Model-View-ViewModel) architecture pattern with dependency injection:

### Architecture Components

#### **Models**
- `Listing`: model representing a classified ad
- `Category`: model representing a listing category (id, name)

#### **ViewModels**
- `ListingViewModel`: Manages listing state, search, category filter and pagination

#### **Views**
- `ListingScreen`: Main screen displaying the listings
- `DetailScreen`: Displays one listing in full

#### **Repository Pattern**
- `ListingRepository`: Data access layer for listings
- `CategoryRepository`: Data access layer for categories

#### **Network Layer**
- `NetworkManager`: HTTP request handling (singleton pattern)
- `EndPoint`: API endpoint configuration
- `CustomError`: Custom error types

#### **Configuration**
- `Configuration/Debug.xcconfig` (Debug) and `Configuration/Prod.xcconfig` (Release) define `API_SCHEME` and `API_HOST`
- `Info.plist` exposes them as `APIScheme` / `APIHost`, and `APIConfig` builds `baseURL` as `<scheme>://<host>`

#### **Localization**
- `Localizable.xcstrings` (String Catalog) with French as the source language and an English translation
- The app follows the device language: an English device shows the UI in English

#### **Dependency Injection**
- `DependencyInjectionHandler`: Centralized dependency injection

#### **Navigation**
- NavigationStack: SwiftUI API (no custom navigation needed)

## Technologies

### Core Technologies
- **Swift**: Swift 6.2 toolchain in Swift 5 language mode, with async/await, MainActor default isolation and approachable concurrency
- **SwiftUI**: Declarative UI framework, iOS 16 deployment target

### Assumptions about the API
- A listing only has a `category_id`, so the app joins it with `/categories` on the client; a listing with an unknown id is shown without a category. A better API would return a `Category` object (id, name, image) inside each listing.
- Listing images can be null (`images_url`, `small` and `thumb`); the app shows a "Pas de photo" fallback in that case and when an image fails to load.
- `Category` filtering is only available locally.

### Tools used and for what
- Claude Code to review the code, write tests and accessibility.

### Others
- The debug delay for the shimmer only exists in DEBUG builds.
