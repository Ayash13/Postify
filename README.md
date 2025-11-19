# Postify

A Flutter application for AI-powered image generation that transforms your photos into stunning visuals using scene-based transformations and custom prompts.

## Features

### 🎨 AI Image Generation

- Transform your photos using AI-powered image generation
- Generate up to 3 variations per image
- Support for batch processing (up to 3 images at once)

### 🏖️ Scene Selection

Choose from predefined scenes to transform your images:

- Beach
- City
- Mountain
- Road Trip
- Cafe
- Sunset
- Adventure
- Luxury

### ✍️ Custom Prompts

- Create unique transformations using custom text prompts
- Combine scene selections with custom prompts for more creative control

### 📸 Image Management

- Upload images from your device gallery or camera
- View generated images in an elegant gallery interface
- Save generated images to your device
- Share images directly from the app

### 👤 User Experience

- Smooth onboarding flow for new users
- Anonymous authentication for quick access
- Dark theme UI with modern glassmorphism design
- Real-time generation progress tracking
- Swipeable card interface for viewing variations

## Setup Instructions

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Firebase project with the following services enabled:
  - Authentication (Anonymous sign-in)
  - Cloud Firestore
  - Cloud Storage
  - Cloud Functions
- Android Studio / Xcode (for mobile development)
- VS Code or Android Studio (recommended IDEs)

### Installation Steps

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd Postify
   ```

2. **Install Flutter dependencies**

   ```bash
   flutter pub get
   ```

3. **Firebase Configuration**

   **Important**: Firebase configuration files are excluded from the repository for security reasons. You need to add your own Firebase configuration files.

   For Android:

   - Download `google-services.json` from your Firebase Console
   - Place it in `android/app/`
   - Ensure the file is properly configured with your Firebase project credentials

   For iOS:

   - Download `GoogleService-Info.plist` from your Firebase Console
   - Place it in `ios/Runner/`
   - Run `pod install` in the `ios/` directory:
     ```bash
     cd ios
     pod install
     cd ..
     ```

   For macOS:

   - Download `GoogleService-Info.plist` from your Firebase Console
   - Place it in `macos/Runner/`

   **Generate `firebase_options.dart`**:

   After adding your Firebase configuration files, generate the `firebase_options.dart` file:

   ```bash
   flutterfire configure
   ```

   This will create `lib/firebase_options.dart` with your Firebase configuration.

4. **Configure Firebase Security Rules**

   Deploy Firestore rules:

   ```bash
   firebase deploy --only firestore:rules
   ```

   Deploy Storage rules:

   ```bash
   firebase deploy --only storage
   ```

5. **Run the application**

   For Android:

   ```bash
   flutter run
   ```

   For iOS:

   ```bash
   flutter run -d ios
   ```

   For a specific device:

   ```bash
   flutter devices  # List available devices
   flutter run -d <device-id>
   ```

### Firebase Cloud Functions Setup

The app requires a Cloud Function named `generateImages` to be deployed. The Firebase Functions are in a separate repository:

**Functions Repository**: [https://github.com/Ayash13/Postify-function.git](https://github.com/Ayash13/Postify-function.git)

To set up and deploy the functions:

```bash
# Clone the functions repository
git clone https://github.com/Ayash13/Postify-function.git
cd Postify-function

# Install dependencies
npm install

# Deploy functions to Firebase
firebase deploy --only functions
```

Make sure the functions are deployed to the same Firebase project that your Flutter app is configured to use.

## Architecture

Postify follows a **feature-based architecture** with clear separation of concerns:

### Project Structure

```
lib/
├── core/                    # Core functionality
│   ├── constants/          # App-wide constants
│   ├── services/           # Business logic services
│   ├── theme/              # App theming
│   ├── transitions/        # Custom page transitions
│   └── utils/              # Utility functions
├── features/               # Feature modules
│   ├── gallery/           # Gallery screen
│   ├── generation/        # Image generation flow
│   ├── home/              # Main home screen
│   ├── onboarding/        # Onboarding flow
│   ├── profile/           # User profile
│   └── splash/            # Splash screen
├── models/                 # Data models
├── widgets/                # Reusable UI components
└── main.dart              # App entry point
```

### Key Components

**State Management**: Uses GetX for navigation and state management, providing reactive programming patterns and dependency injection.

**Service Layer**:

- `AuthService`: Handles Firebase Authentication
- `ImageGenerationService`: Manages AI image generation via Cloud Functions
- `StorageService`: Handles image uploads and downloads
- `ImageDataService`: Manages image metadata in Firestore
- `BatchService`: Handles batch generation operations

**Navigation**: GetX routing system with named routes and custom transitions.

**UI Architecture**:

- Widget-based composition
- Reusable components (GlassCard, RoundedIconButton, etc.)
- Responsive design utilities
- Custom animations using flutter_animate

### Data Flow

1. **Image Upload**: User selects image → Uploaded to Firebase Storage → URL stored
2. **Generation Request**: User selects scenes/prompts → Service calls Cloud Function → Function processes request
3. **Result Handling**: Generated images returned → Stored in Storage → Metadata saved to Firestore
4. **Display**: Images loaded from Storage → Displayed in gallery → User can save/share

## Security Approach

Postify implements multiple layers of security to protect user data and ensure safe operations:

### Authentication

- **Anonymous Authentication**: Users can sign in anonymously for quick access without requiring personal information
- **Firebase Auth Integration**: Leverages Firebase's secure authentication system
- **Session Management**: Automatic session handling with auth state listeners

### Firestore Security Rules

- **User Isolation**: Each user can only access their own data
- **Owner Verification**: Rules verify that the authenticated user matches the resource owner
- **Read/Write Protection**: Users can only read and write their own documents

```javascript
// Users can only access their own data
match /users/{userId} {
  allow read, write: if isOwner(userId);

  match /images/{imageId} {
    allow read, write: if isOwner(userId);
  }
}
```

### Storage Security Rules

- **Authentication Required**: All storage operations require authentication
- **File Size Limits**: Maximum file size of 10MB per upload
- **Content Type Validation**: Only image files are allowed
- **User Path Isolation**: Files are stored in user-specific paths

```javascript
// Users can only access their own storage
match /users/{userId}/{allPaths=**} {
  allow read: if isOwner(userId);
  allow write: if isOwner(userId)
               && request.resource.size < 10 * 1024 * 1024
               && request.resource.contentType.matches('image/.*');
}
```

### Cloud Functions Security

- **Authentication Checks**: Functions verify user authentication before processing
- **Input Validation**: Request parameters are validated server-side
- **Error Handling**: Secure error messages that don't expose internal details
- **Timeout Protection**: Request timeouts prevent resource exhaustion

### Data Privacy

- **No Personal Data Collection**: Anonymous authentication means no personal information is collected
- **User Data Isolation**: All user data is strictly isolated by user ID
- **Secure Storage**: Images and metadata are stored securely in Firebase

### Best Practices

- **Client-Side Validation**: Input validation on the client for better UX
- **Server-Side Enforcement**: All security rules enforced on Firebase servers
- **Error Handling**: Graceful error handling without exposing sensitive information
- **Secure Communication**: All communication uses HTTPS/TLS encryption

## Technologies Used

- **Flutter**: Cross-platform UI framework
- **Firebase**:
  - Authentication (Anonymous)
  - Cloud Firestore (Database)
  - Cloud Storage (File storage)
  - Cloud Functions (Backend processing)
- **GetX**: State management and navigation
- **Google Fonts**: Typography
- **Flutter Animate**: Animation library
- **Image Picker**: Image selection from device
- **Share Plus**: Social sharing functionality

## License

This project is private and not licensed for public use.
