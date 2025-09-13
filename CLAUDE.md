# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
Flutter-based recipe app with Node.js backend and PostgreSQL database. Features clean Material Design 3 UI, recipe browsing with categories, search functionality, user authentication, and favorites system with persistent storage.

## Architecture & Key Concepts

### State Management Pattern
- **Provider Architecture**: Three main providers handle app state:
  - `RecipeProvider`: Recipe data, categories, search, and pagination
  - `FavoritesProvider`: User favorites with local and remote sync
  - `UserProvider`: Authentication state and user sessions
- **Multi-Provider Setup**: All providers wrapped in `main.dart` with `MultiProvider`
- **Consumer Pattern**: UI components use `Consumer<T>` widgets to rebuild on state changes

### API Communication
- **Base URL Configuration**: `http://10.0.2.2:3000/api` (Android emulator) in `ApiService`
- **Error Handling**: Custom `ApiException` class for network and server errors
- **Timeout Management**: 30-second timeout for all requests
- **Request Methods**: Centralized `_makeRequest()` helper handles all HTTP verbs

### Database Architecture
- **PostgreSQL Schema**: Users, recipes, categories, and favorites tables
- **JSON Fields**: Ingredients and instructions stored as JSON arrays in recipes table
- **Connection Pooling**: Configured in `backend/src/models/database.js`
- **Sample Data**: Initial categories and recipes populated via `schema.sql`

## Development Commands

### Environment Setup & Verification
```bash
flutter doctor                        # Check Flutter installation
node --version && psql --version      # Verify Node.js (20.16.0+) and PostgreSQL (16.10+)
```

### Database Operations
```bash
# Windows PostgreSQL service
net start postgresql-x64-16

# Database initialization
createdb recipe_app_db
cd backend && npm run init-db

# Manual schema updates
psql -d recipe_app_db -f backend/sql/schema.sql
```

### Backend Development
```bash
cd backend
npm install                           # Install all dependencies
npm run dev                           # Development server with nodemon (port 3000)
npm test                              # Run Jest test suite
npm run lint                          # ESLint code analysis
node src/server.js                    # Direct server start
```

### Flutter Development
```bash
cd flutter_app
flutter pub get                       # Install dependencies
flutter run -d <device-id>            # Run on specific device
flutter run --hot                     # Enable hot reload (default)
flutter build apk --release          # Release APK build
flutter test --coverage              # Run tests with coverage
flutter analyze --fatal-infos        # Strict static analysis
flutter clean && flutter pub get     # Clean rebuild
```

### Development Workflow
```bash
# Terminal 1: Backend with auto-restart
cd backend && npm run dev

# Terminal 2: Flutter with hot reload  
cd flutter_app && flutter run

# Terminal 3: Database monitoring
psql -d recipe_app_db
```

## Key Configuration Files

### Flutter Dependencies (pubspec.yaml)
- **State Management**: `provider: ^6.1.0`, `flutter_bloc: ^8.1.3`
- **HTTP & API**: `http: ^1.1.0`, `dio: ^5.4.0`
- **UI Components**: `cached_network_image: ^3.3.0`, `material_design_icons_flutter: ^7.0.7296`
- **Storage**: `shared_preferences: ^2.2.2`, `sqflite: ^2.3.0`
- **Animations**: `flutter_staggered_animations: ^1.1.1`, `shimmer: ^3.0.0`

### Backend API Structure
- **Express Server**: `src/server.js` with middleware (CORS, Helmet, JSON parsing)
- **Route Organization**: Separate route files for recipes, categories, favorites, users
- **Database Models**: Connection pooling and query helpers in `src/models/database.js`
- **Environment**: `.env` file for database credentials and configuration

## Critical API Endpoints

### Recipe Management
- `GET /api/recipes?category=X&search=Y&page=N&limit=M` - Paginated recipe list with filtering
- `GET /api/recipes/:id` - Single recipe with category information
- `POST /api/recipes` - Create recipe (admin functionality)

### User & Favorites
- `POST /api/users/register` & `POST /api/users/login` - Authentication endpoints
- `GET /api/favorites?user_id=X` - User's favorited recipes
- `POST /api/favorites` - Add recipe to favorites
- `DELETE /api/favorites/recipe/:recipe_id?user_id=X` - Remove from favorites

### Data Structure
- **Recipes**: JSON arrays for ingredients/instructions, prep/cook times, difficulty levels
- **Categories**: Name, image_url, recipe count aggregation
- **Users**: bcrypt hashed passwords, email-based authentication

## Testing & Debugging

### Flutter Testing
```bash
flutter test test/widget_test.dart     # Single test file
flutter test --plain-name "RecipeCard" # Test by name pattern
flutter test --coverage --test-randomize-ordering-seed=42
```

### Backend Testing
```bash
cd backend
npm test -- --testNamePattern="Recipe API" # Specific test suite
npm test -- --watch                   # Watch mode during development
```

### Debug Configuration
- **Flutter Debug**: Hot reload enabled by default, debug console in IDE
- **API Debug**: Server logs all queries with execution time in development
- **Database Debug**: Query logging enabled in `database.js`

## Environment & Build Configuration

### Local Development
- **Backend Port**: 3000 (configurable via `PORT` env variable)
- **Database**: Local PostgreSQL on port 5432
- **Flutter**: Debug mode with hot reload

### Android Configuration
- **Manifest**: Internet permissions, camera access for future features
- **Network Security**: `usesCleartextTraffic="true"` for local API calls
- **Build**: Release APK via `flutter build apk --release`

## Common Troubleshooting

### API Connection Issues
- Verify backend server running on port 3000
- Check `ApiService.baseUrl` matches your development environment
- Android emulator uses `10.0.2.2`, iOS simulator uses `localhost`

### Database Connection
- Ensure PostgreSQL service is running: `net start postgresql-x64-16`
- Verify database exists: `psql -l | grep recipe_app_db`
- Reset schema: `npm run init-db` in backend directory

### State Management
- Provider state not updating: Check `Consumer<T>` wrapper and `notifyListeners()` calls
- Authentication state: User sessions persisted via `SharedPreferences`
- Favorites sync: Local favorites list synced with API on user actions