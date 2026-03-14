# AquaTrack - Advanced Pond & Aquarium Management

AquaTrack is a premium, iOS-style Flutter application designed for aquatic enthusiasts to monitor water quality, track maintenance, and manage complex pond volumes.

## ✨ Features

### 🌊 Advanced Pond Management
- **Complex Volume Calculations**: Support for rectangular, cylindrical, and custom multi-level shapes.
- **Modifier Support**: Account for islands, cutouts, and other displacements in volume.
- **Detailed Tracking**: Individual tier tracking for multi-level setups.

### 🧪 Water Quality Monitoring
- **Parameter Logging**: Tracks PH, Ammonia, Nitrite, Nitrate, Temperature, and more.
- **Trend Analysis**: Interactive charts visualizing parameter changes over time.
- **Alert System**: Context-aware notifications for parameter spikes or overdue tests.

### 🛠️ Maintenance & Reports
- **Scheduled Tasks**: Maintenance logging for water changes, filter cleaning, and more.
- **Status Reminders**: Get notified when maintenance is overdue.
- **Comprehensive Reports**: Summary statistics and health trends at a glance.

### 🎨 Premium UI/UX
- **iOS Aesthetic**: Sleek, rounded cards, clean typography, and standard iOS spacing.
- **Animations**: Fluid transitions and micro-animations for a premium feel.
- **Dark Mode**: Fully polished dark theme for all screens.
- **Robust Loading**: Shimmer loaders and clear empty states throughout.

## 🏗️ Architecture

- **Framework**: Flutter
- **State Management**: Riverpod (Modular providers)
- **Routing**: GoRouter (Shell routes for navigation)
- **Database**: Firebase Cloud Firestore
- **Authentication**: Firebase Auth (Ready for production)
- **Local Notifications**: `flutter_local_notifications` for reminders.

## 🚀 Recent Improvements (Build Fixes)
- **Model Standardization**: Unified `PondModel` path and advanced schema across the app.
- **Dependency Resolution**: Updated `flutter_local_notifications` to v21.0.0 and fixed `timezone` version conflicts.
- **Android Compatibility**: Enabled core library desugaring in Gradle to support modern Java APIs.
- **Clean Code**: Removed unused CSV export features and corrected type mismatches across 10+ core files.

## 🔮 Future Enhancements
- **AI-Powered Diagnostics**: Suggesting treatments based on water quality patterns.
- **IoT Integration**: Real-time sensor data for continuous monitoring.
- **Multi-User Collaboration**: Share pond data with team members or family.
- **Enhanced Media**: Support for video logs of aquatic life health.

---
*Built with ❤️ for the AquaTrack community.*
