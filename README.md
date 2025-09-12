# Recipe App - Flutter & PostgreSQL

A mobile recipe application built with Flutter and Node.js backend, inspired by modern recipe apps with clean UI and comprehensive functionality.

## Features

### 🍳 Recipe Management
- Browse recipes by categories (Breakfast, Lunch, Dinner, etc.)
- Search recipes by name, ingredients, or description
- View detailed recipe information with ingredients and instructions
- Difficulty levels (Easy, Medium, Hard) with color coding
- Prep time, cook time, and servings information

### ❤️ Favorites System
- Add/remove recipes from favorites
- Persistent favorites across app sessions
- Quick access to favorite recipes

### 👤 User Management
- User registration and login
- Guest mode for browsing without account
- Profile management
- Secure password handling with bcrypt

### 📱 Modern UI/UX
- Material Design 3 with custom color scheme
- Responsive grid layout
- Smooth animations and transitions
- Loading states and error handling
- Pull-to-refresh functionality

## Architecture

### Frontend (Flutter)
- **State Management**: Provider pattern
- **HTTP Client**: Dio with error handling
- **Local Storage**: SharedPreferences
- **Image Caching**: CachedNetworkImage
- **Navigation**: Material page routes

### Backend (Node.js + Express)
- **Database**: PostgreSQL with connection pooling
- **Authentication**: bcrypt for password hashing
- **API**: RESTful endpoints with JSON responses
- **Security**: Helmet, CORS, input validation
- **Error Handling**: Centralized error middleware

### Database Schema
- **Users**: Authentication and profile data
- **Categories**: Recipe categorization
- **Recipes**: Complete recipe information with JSON fields
- **Favorites**: User-recipe relationship tracking

## Getting Started

### Prerequisites
- Flutter SDK (3.0+)
- Android Studio / Xcode
- Node.js (20.16.0+)
- PostgreSQL (16.10+)
- Git (2.46.0+)

### Installation

1. **Clone the repository**
   ```bash
   git clone git@github.com:S5245510/TestReceipt.git
   cd testreceiptapp
   ```

2. **Setup PostgreSQL Database**
   ```bash
   createdb recipe_app_db
   psql -d recipe_app_db -f backend/sql/schema.sql
   ```

3. **Install Backend Dependencies**
   ```bash
   cd backend
   npm install
   cp .env.example .env
   # Edit .env file with your database credentials
   ```

4. **Install Flutter Dependencies**
   ```bash
   cd flutter_app
   flutter pub get
   ```

### Running the Application

1. **Start PostgreSQL Service**
   ```bash
   # Windows
   net start postgresql-x64-16
   ```

2. **Start Backend Server**
   ```bash
   cd backend
   npm run dev
   # Server runs on http://localhost:3000
   ```

3. **Run Flutter App**
   ```bash
   cd flutter_app
   flutter run
   # Or use Android Studio/VS Code Flutter extension
   ```

## Development Commands

### Backend
```bash
npm run start      # Production server
npm run dev        # Development server with nodemon
npm test           # Run tests
npm run lint       # ESLint
npm run init-db    # Initialize database schema
```

### Flutter
```bash
flutter run                 # Run on device/emulator
flutter build apk          # Build Android APK
flutter test               # Run tests
flutter analyze           # Static analysis
flutter clean             # Clean build files
flutter doctor            # Check Flutter setup
```

### Database
```bash
psql -d recipe_app_db     # Connect to database
npm run init-db           # Initialize/reset schema
```

## API Endpoints

### Recipes
- `GET /api/recipes` - List recipes (with pagination and filtering)
- `GET /api/recipes/:id` - Get recipe details
- `POST /api/recipes` - Create recipe
- `PUT /api/recipes/:id` - Update recipe
- `DELETE /api/recipes/:id` - Delete recipe

### Categories
- `GET /api/categories` - List all categories
- `GET /api/categories/:id` - Get category details
- `GET /api/categories/:id/recipes` - Get recipes by category

### Favorites
- `GET /api/favorites?user_id=:id` - Get user favorites
- `POST /api/favorites` - Add to favorites
- `DELETE /api/favorites/:id` - Remove from favorites

### Users
- `POST /api/users/register` - Register user
- `POST /api/users/login` - Login user
- `GET /api/users/:id` - Get user profile
- `GET /api/users/:id/stats` - Get user statistics

## Project Structure

```
testreceiptapp/
├── backend/                    # Node.js API server
│   ├── src/
│   │   ├── routes/            # API endpoints
│   │   ├── models/            # Database models
│   │   ├── middleware/        # Express middleware
│   │   └── utils/             # Utility functions
│   ├── sql/                   # Database schema
│   └── package.json           # Node.js dependencies
├── flutter_app/               # Flutter mobile app
│   ├── lib/
│   │   ├── models/            # Data models
│   │   ├── providers/         # State management
│   │   ├── screens/           # UI screens
│   │   ├── services/          # API services
│   │   ├── widgets/           # Reusable widgets
│   │   └── utils/             # App utilities
│   └── pubspec.yaml          # Flutter dependencies
├── docs/                      # Documentation
├── CLAUDE.md                  # Development guide
└── README.md                  # This file
```

## Dependencies

### Flutter (pubspec.yaml)
- `provider`: State management
- `http` & `dio`: HTTP client
- `cached_network_image`: Image caching
- `shared_preferences`: Local storage
- `material_design_icons_flutter`: Additional icons

### Backend (package.json)  
- `express`: Web framework
- `pg`: PostgreSQL client
- `bcryptjs`: Password hashing
- `cors`: Cross-origin requests
- `helmet`: Security headers
- `dotenv`: Environment variables

## Development Workflow

1. **Database Changes**: Update `backend/sql/schema.sql`
2. **API Changes**: Add routes in `backend/src/routes/`
3. **Flutter Models**: Update models in `flutter_app/lib/models/`
4. **UI Changes**: Update screens/widgets in `flutter_app/lib/`
5. **Testing**: Run backend tests with `npm test`, Flutter tests with `flutter test`

## Deployment

### Backend
- **Production**: Use PM2 or Docker
- **Environment**: Set production environment variables
- **Database**: Use managed PostgreSQL service

### Flutter
- **Android**: `flutter build apk --release`
- **iOS**: `flutter build ios --release`
- **Distribution**: Google Play Store / Apple App Store

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- UI/UX inspired by the Tasty Meal Recipes case study by Seven Square Tech
- Flutter community for excellent documentation and packages
- PostgreSQL team for the robust database system

---

**Recipe App v1.0.0** - Making cooking simple and enjoyable! 🍳✨