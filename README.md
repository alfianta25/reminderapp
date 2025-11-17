# RemindMe - Smart Reminder App

A modern Flutter reminder app built with clean architecture, BLoC state management, and Material Design 3.

## ✨ Features

### 🕐 Time-Based Reminders
- Set multiple reminders throughout the day
- Precise time scheduling with date/time picker
- Local notifications with catchy motivational phrases
- Automatic notification scheduling

### 📍 Location-Based Reminders
- Set reminders for specific locations
- GPS-based location detection
- Automatic triggering when entering location radius (100m)
- Current location capture with one tap

### 💾 Persistent Storage
- Local database using Hive for offline storage
- Fast and efficient data persistence
- No internet required for core functionality

### 🎨 Modern UI/UX
- Material Design 3 with Google Fonts (Poppins)
- Gradient cards with smooth animations
- Intuitive and user-friendly interface
- Catchy motivational phrases
- Clean and minimal design

## 🏗️ Architecture

### Clean Architecture Layers
```
lib/
├── core/                 # Core utilities and services
│   ├── constants/        # App constants and phrases
│   ├── services/         # Notification & Location services
│   └── utils/           # Utility functions
├── data/                # Data layer
│   ├── datasources/     # Local data source (Hive)
│   ├── models/          # Data models with Hive adapters
│   └── repositories/    # Repository implementations
├── domain/              # Domain layer
│   ├── entities/        # Business entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/        # Business use cases
└── presentation/        # Presentation layer
    ├── bloc/            # BLoC state management
    ├── pages/           # UI screens
    └── widgets/         # Reusable UI components
```

### Key Technologies
- **State Management**: BLoC Pattern with flutter_bloc
- **Local Storage**: Hive (NoSQL database)
- **Notifications**: flutter_local_notifications
- **Location Services**: geolocator + permission_handler
- **UI**: Material Design 3 + Google Fonts
- **Architecture**: Clean Architecture with SOLID principles

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.6.1+)
- Dart SDK
- Android Studio / VS Code
- Android/iOS device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd reminderapp
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Permissions

The app requires the following permissions:
- **Location**: For location-based reminders
- **Notifications**: For reminder alerts
- **Internet**: For Google Fonts (cached after first load)

## 📱 Usage

### Creating Time-Based Reminders
1. Tap the "Add Reminder" button
2. Enter title and optional description
3. Select "Time Based" reminder type
4. Choose date and time
5. Tap "Create Reminder"

### Creating Location-Based Reminders
1. Tap the "Add Reminder" button
2. Enter title and optional description
3. Select "Location Based" reminder type
4. Enter location name
5. Tap "Use Current Location" to capture GPS coordinates
6. Tap "Create Reminder"

### Managing Reminders
- View all reminders on the home screen
- Delete reminders by tapping the delete icon
- Reminders are automatically sorted by creation time

## 🔧 Technical Implementation

### State Management (BLoC)
```dart
// Events
LoadReminders()          // Load all reminders
AddReminderEvent()       // Add new reminder
DeleteReminderEvent()    // Delete reminder

// States
ReminderInitial()        // Initial state
ReminderLoading()        // Loading state
ReminderLoaded()         // Loaded with data
ReminderError()          // Error state
```

### Data Models
```dart
class Reminder {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isActive;
  final ReminderType type;  // time or location
  final double? latitude;
  final double? longitude;
  final String? locationName;
}
```

### Services
- **NotificationService**: Handles local notifications
- **LocationService**: Manages GPS and permissions
- **LocationMonitorService**: Monitors location changes

## 🎯 Key Features Implementation

### Motivational Phrases
```dart
static const List<String> motivationalPhrases = [
  "Time to shine! ✨",
  "You've got this! 💪",
  "Ready to conquer? 🚀",
  "Let's make it happen! 🎯",
  "Your moment awaits! ⭐",
];
```

### Location Monitoring
- Continuous GPS monitoring when location reminders exist
- 100-meter radius detection
- Automatic reminder deactivation after triggering
- Battery-optimized location updates

### Notification System
- Scheduled notifications for time-based reminders
- Instant notifications for location-based reminders
- Custom notification channels
- Rich notification content with emojis

## 🔮 Future Enhancements

- [ ] Recurring reminders (daily, weekly, monthly)
- [ ] Reminder categories and tags
- [ ] Voice notes for reminders
- [ ] Reminder sharing between devices
- [ ] Weather-based reminders
- [ ] Integration with calendar apps
- [ ] Dark mode theme
- [ ] Backup and restore functionality

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Support

For support, please open an issue in the GitHub repository.
