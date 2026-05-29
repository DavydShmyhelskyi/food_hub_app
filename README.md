# FoodHub

A Flutter recipe search app built for the Individual Plan project at Ostroh Academy (2026).

## About

**FoodHub** lets users discover, search, and save their favourite recipes from around the world using the free [TheMealDB API](https://www.themealdb.com/api.php). Users can create an account, search recipes by name or category, view step-by-step instructions with ingredients, and save favourites that sync across devices via Firebase.

## Screenshots

| Login | Home | Search |
|-------|------|--------|
| ![Login](screenshots/01_login.png) | ![Home](screenshots/03_home.png) | ![Search](screenshots/04_search.png) |

| Details | Favorites | Profile |
|---------|-----------|---------|
| ![Details](screenshots/05_details.png) | ![Favorites](screenshots/07_favorites.png) | ![Profile](screenshots/08_profile.png) |

| Settings | Photo Picker |
|----------|-------------|
| ![Settings](screenshots/10_settings.png) | ![Photo](screenshots/09_profile_photo_picker.png) |

## Technical Stack

| Technology | Version | Purpose |
|---|---|---|
| Flutter | >= 3.24 | UI framework |
| Dart | >= 3.5 | Language |
| flutter_riverpod | ^2.6.1 | State management |
| go_router | ^14.6.3 | Navigation |
| firebase_core | ^3.10.0 | Firebase SDK |
| firebase_auth | ^5.4.0 | Authentication |
| cloud_firestore | ^5.6.0 | Cloud database |
| firebase_storage | ^12.4.0 | File storage |
| http | ^1.2.2 | API requests |
| shared_preferences | ^2.3.4 | Local storage |
| image_picker | ^1.1.2 | Camera / Gallery |
| intl + flutter_localizations | ^0.20.1 | Localization (UK/EN/PL) |

## Features

- **Authentication**: Sign Up, Sign In, Sign Out, Password Reset via Firebase Auth
- **Recipe Search**: Real-time search with TheMealDB API
- **Category Filter**: Browse recipes by cuisine category
- **Recipe Details**: Ingredients list, step-by-step instructions, Hero animation
- **Favourites**: Save/remove favourites synced to Firestore in real-time
- **Profile**: View and edit profile, upload photo from camera or gallery
- **Settings**: Toggle Light/Dark/System theme, switch language (Ukrainian/English/Polish)
- **Localization**: Full UI in 3 languages with persistent language preference
- **Offline Cache**: Last API response cached in SharedPreferences

## Project Structure

```
lib/
+-- main.dart              # Entry point, ProviderScope
+-- app.dart               # MaterialApp.router + GoRouter
+-- firebase_options.dart  # Firebase config (not committed to Git)
+-- core/
|   +-- constants/         # API URLs
|   +-- theme/             # MD3 ThemeData (light + dark)
|   +-- router/            # GoRouter with auth redirect
|   +-- l10n/              # ARB files: EN / UK / PL
|   +-- utils/             # Extensions
+-- features/
    +-- auth/              # Firebase Auth (data / domain / presentation)
    +-- home/              # TheMealDB search & categories
    +-- details/           # Meal details with Hero animation
    +-- favorites/         # Firestore CRUD with real-time stream
    +-- profile/           # Photo upload, settings (theme & language)
```

## Getting Started

### Prerequisites

- Flutter >= 3.24 (`flutter --version`)
- A Firebase project with Authentication (Email/Password), Firestore, and Storage enabled

### Setup

1. Clone the repository and install dependencies:
   ```bash
   flutter pub get
   ```

2. Configure Firebase:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` with your real credentials.

3. Generate localizations:
   ```bash
   flutter gen-l10n
   ```

4. Run the app:
   ```bash
   flutter run
   ```

### Run Tests

```bash
flutter test
```

## Architecture

Clean Architecture with Feature-First folder structure:

- **domain/** - Interfaces (`abstract class Repository`) and pure models with `fromJson`/`toJson`
- **data/** - API clients, Firebase data sources, repository implementations
- **presentation/** - Riverpod providers (`AsyncNotifier`/`Notifier`), `ConsumerWidget` screens

## API

Uses the free [TheMealDB API](https://www.themealdb.com/api.php) (no API key required).

## Localization

All UI strings are in ARB files in `lib/core/l10n/`: English (`app_en.arb`), Ukrainian (`app_uk.arb`), Polish (`app_pl.arb`). Language preference is persisted in SharedPreferences.
