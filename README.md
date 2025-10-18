# Pet Finder App

A Flutter app for discovering and favoriting cat breeds using The Cat API.

## 📱 Features

- Browse cat breeds with images
- Search cats by name
- Filter by country (Egypt)
- Add/remove favorites
- Persistent favorites storage
- Clean Material Design UI

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK (3.9.2+)
- Dart SDK
- Android Studio / VS Code
- Device or Emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd pet_finder
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Run tests**
   ```bash
   # Unit & Widget tests
   flutter test
   
   # Integration tests
   flutter test integration_test/
   ```

## 🔄 Git Workflow

### Branch Strategy
- `main` - Production ready code
- `develop` - Development integration branch
- `feature/*` - Feature development branches

### Workflow Process
1. **Create feature branch** from `develop`
   ```bash
   git checkout develop
   git checkout -b feature/new-feature
   ```

2. **Develop and commit** changes
   ```bash
   git add .
   git commit -m "feat: add new feature"
   ```

3. **Push and create PR** to `develop`
   ```bash
   git push origin feature/new-feature
   ```

4. **Merge to main** after testing
   ```bash
   git checkout main
   git merge develop
   ```

### Current Branches
- `feature/add_testing_to_app` - Testing implementation
- `feature/view_and_view_model` - UI components
- `feature/fetch_data` - API integration

## 🧪 Tests Performed

### Unit Tests (16 tests)
- **Cat Model**: JSON serialization, copyWith, edge cases
- **FavoritesService**: CRUD operations, storage handling
- **ApiCalls**: HTTP mocking, error scenarios
- **Cubits**: State management, business logic

### Integration Tests (5 tests)
- **User Flows**: Search → Filter → Favorite workflows
- **Navigation**: Page transitions
- **End-to-End**: Complete app functionality

### Mocked Testing
- **HTTP Client**: Mockito for reliable API testing
- **SharedPreferences**: Mocked storage operations

## 🏗️ Architecture

```
lib/
├── main.dart                 # App entry point
├── core/extensions/          # String extensions
├── cubit/                    # State management
├── data/                     # API calls
├── models/                   # Data models
├── services/                 # Business services
└── view/                     # UI components
    └── widgets/              # Reusable widgets
```



## 🎯 Key Features Tested

- ✅ Cat data fetching and display
- ✅ Search functionality
- ✅ Category filtering (Egypt)
- ✅ Favorites add/remove
- ✅ Navigation flows
- ✅ Error handling
- ✅ Offline behavior

