# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
Flutter-based recipe app with Node.js backend and PostgreSQL database, inspired by the Tasty Meal Recipes case study. The app features clean UI, recipe categorization, favorites system, and video tutorials.

## Architecture
- **Frontend**: Flutter (cross-platform mobile app)
- **Backend**: Node.js with Express.js API server
- **Database**: PostgreSQL with connection pooling
- **Version Control**: Git with GitHub remote (git@github.com:S5245510/TestReceipt.git)

## Development Commands

### Prerequisites Check
```bash
flutter doctor                    # Verify Flutter installation
node --version                   # Verify Node.js (v20.16.0+)
psql --version                   # Verify PostgreSQL (16.10+)
git --version                    # Verify Git (2.46.0+)
```

### Database Setup
```bash
# Start PostgreSQL service
net start postgresql-x64-16     # Windows service
createdb recipe_app_db           # Create database
psql -d recipe_app_db -f backend/sql/schema.sql  # Initialize schema
```

### Backend Development
```bash
cd backend
npm install                      # Install dependencies
npm run dev                      # Start development server (port 3000)
npm run start                    # Start production server
npm test                         # Run backend tests
npm run lint                     # Lint backend code
```

### Flutter Development
```bash
cd flutter_app
flutter pub get                  # Install Flutter dependencies
flutter run                      # Run app on connected device/emulator
flutter build apk               # Build APK for Android
flutter test                    # Run Flutter tests
flutter analyze                 # Static analysis
```

### Full Stack Development
```bash
# Terminal 1: Start backend
cd backend && npm run dev

# Terminal 2: Start Flutter app
cd flutter_app && flutter run
```

## Project Structure
```
testreceiptapp/
├── flutter_app/                # Flutter mobile application
│   ├── lib/
│   │   ├── main.dart           # App entry point
│   │   ├── models/             # Data models
│   │   ├── services/           # API services
│   │   ├── screens/            # UI screens
│   │   └── widgets/            # Reusable widgets
│   ├── android/                # Android configuration
│   ├── pubspec.yaml           # Flutter dependencies
│   └── test/                  # Flutter tests
├── backend/                   # Node.js API server
│   ├── src/
│   │   ├── routes/            # API route handlers
│   │   ├── models/            # Database models
│   │   ├── middleware/        # Express middleware
│   │   └── utils/             # Utility functions
│   ├── sql/                   # Database schema and migrations
│   ├── package.json           # Node.js dependencies
│   └── tests/                 # Backend tests
├── docs/                      # Documentation
├── CLAUDE.md                  # This file
└── README.md                  # Project documentation
```

## Key Dependencies

### Flutter (pubspec.yaml)
- **http**: ^1.1.0 (loose version for API calls)
- **sqflite**: ^2.3.0 (local database)
- **path_provider**: ^2.1.0 (file system access)
- **cached_network_image**: ^3.3.0 (image caching)
- **video_player**: ^2.8.0 (video tutorials)

### Backend (package.json)
- **express**: ^4.18.0 (web framework)
- **pg**: ^8.11.0 (PostgreSQL client)
- **cors**: ^2.8.5 (CORS middleware)
- **helmet**: ^7.1.0 (security headers)
- **nodemon**: ^3.0.0 (development server)

## Database Schema
- **recipes**: id, title, description, ingredients, instructions, category_id, video_url, created_at
- **categories**: id, name, image_url
- **favorites**: id, user_id, recipe_id, created_at
- **users**: id, email, password_hash, created_at

## API Endpoints
- GET /api/recipes - List all recipes
- GET /api/recipes/:id - Get recipe details
- GET /api/categories - List categories
- POST /api/favorites - Add to favorites
- DELETE /api/favorites/:id - Remove from favorites

## Development Workflow
1. Start PostgreSQL service
2. Initialize/update database schema
3. Start backend server (`npm run dev`)
4. Start Flutter app (`flutter run`)
5. Use Android emulator or physical device for testing

## Build Process
- Backend: `npm run build` (if TypeScript) or direct Node.js execution
- Frontend: `flutter build apk` for Android release build
- Database migrations: Manual execution of SQL files in `backend/sql/`

## Testing Strategy
- Backend: Jest/Mocha unit tests for API endpoints
- Frontend: Flutter widget tests and integration tests
- Database: Test data fixtures in `backend/tests/fixtures/`

## Environment Configuration
- Backend port: 3000 (configurable via PORT env var)
- Database: PostgreSQL on default port 5432
- Flutter debug: Hot reload enabled by default