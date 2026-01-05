# 🌊 LifeFlow

A beautiful, comprehensive personal growth and time management Flutter app that helps you flow through life with intention and balance.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

## ✨ Features

### 📋 Task Management
- Create and organize tasks by life areas (Career, Health, Relationships, Personal Growth, Finance, Hobbies)
- Set priorities (Low, Medium, High, Urgent)
- Due date and time tracking
- Task rollover for incomplete items
- Subtasks support
- Rich filtering and sorting options

### 🎯 Goal Setting
- Set goals across multiple timeframes (Daily, Weekly, Monthly, Quarterly, Yearly, Life Goals)
- Break down goals into milestones
- Track progress visually
- Add motivation and rewards
- Smart filtering by timeframe and life area
- Automatic progress calculation from milestones

### 💪 Habit Tracking
- Daily, weekly, and custom frequency habits
- Streak tracking with visual indicators
- Habit completion history
- Categorize by life areas
- Reminder notifications
- Best streak records

### 🧘 Daily Reflection
- Mood tracking (5 levels)
- Energy level assessment
- Gratitude journaling
- Daily wins tracking
- Learning documentation
- Life area ratings
- Weekly mood trends
- Past reflections archive

### ⏱️ Focus Mode (Pomodoro Timer)
- Customizable focus sessions (default 25 min)
- Short and long break timers
- Session tracking
- Visual progress indicator
- Daily focus statistics
- Optional task association

### 📊 Analytics Dashboard
- Productivity score (composite metric)
- Weekly activity charts
- Task and habit completion rates
- Life balance radar
- Streak summaries
- Period selection (7/14/30 days)

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Android Studio / VS Code with Flutter extensions
- An Android emulator or iOS simulator (or physical device)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/lifeflow.git
   cd lifeflow
   ```

2. **Download font files**
   
   Download the following fonts from [Google Fonts](https://fonts.google.com/) and place them in `assets/fonts/`:

   **Poppins** (https://fonts.google.com/specimen/Poppins):
   - Poppins-Light.ttf
   - Poppins-Regular.ttf
   - Poppins-Medium.ttf
   - Poppins-SemiBold.ttf
   - Poppins-Bold.ttf

   **Space Grotesk** (https://fonts.google.com/specimen/Space+Grotesk):
   - SpaceGrotesk-Regular.ttf
   - SpaceGrotesk-Medium.ttf
   - SpaceGrotesk-Bold.ttf

   Or use the download script:
   ```bash
   # On macOS/Linux
   cd assets/fonts
   
   # Download Poppins
   curl -L "https://fonts.google.com/download?family=Poppins" -o poppins.zip
   unzip poppins.zip -d poppins_temp
   cp poppins_temp/Poppins-{Light,Regular,Medium,SemiBold,Bold}.ttf .
   rm -rf poppins_temp poppins.zip
   
   # Download Space Grotesk
   curl -L "https://fonts.google.com/download?family=Space+Grotesk" -o space.zip
   unzip space.zip -d space_temp
   cp space_temp/SpaceGrotesk-{Regular,Medium,Bold}.ttf .
   rm -rf space_temp space.zip
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Project Structure

```
lib/
├── main.dart                    # App entry point
└── app/
    ├── core/
    │   ├── bindings/            # Dependency injection
    │   ├── constants/           # App constants & strings
    │   ├── services/            # Storage & notifications
    │   └── theme/               # Colors, typography, theme
    ├── data/
    │   └── models/              # Data models (Task, Goal, Habit, Reflection)
    ├── modules/
    │   ├── analytics/           # Analytics dashboard
    │   ├── focus/               # Pomodoro timer
    │   ├── goals/               # Goal management
    │   ├── habits/              # Habit tracking
    │   ├── home/                # Home dashboard
    │   ├── main/                # Main navigation
    │   ├── onboarding/          # First-time setup
    │   ├── reflection/          # Daily reflection
    │   ├── splash/              # Splash screen
    │   └── tasks/               # Task management
    └── routes/                  # Navigation routes
```

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `get` | State management & navigation |
| `get_storage` | Local data persistence |
| `flutter_local_notifications` | Reminder notifications |
| `timezone` | Timezone handling |
| `intl` | Date/time formatting |
| `uuid` | Unique ID generation |
| `percent_indicator` | Progress indicators |
| `fl_chart` | Charts and graphs |
| `flutter_staggered_animations` | List animations |
| `iconsax` | Modern icon set |

## 🎨 Design System

### Colors
- **Primary**: Indigo (#6366F1)
- **Career**: Blue (#3B82F6)
- **Health**: Rose (#F43F5E)
- **Relationships**: Purple (#A855F7)
- **Personal Growth**: Green (#22C55E)
- **Finance**: Amber (#F59E0B)
- **Hobbies**: Cyan (#06B6D4)

### Typography
- **Headings**: Poppins
- **Body**: Poppins
- **Numbers/Timer**: Space Grotesk

## 🔧 Configuration

### Notification Setup

For iOS, add to `ios/Runner/Info.plist`:
```xml
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```

For Android, notifications work out of the box with the included configuration.

### Storage

The app uses GetStorage for local persistence. Data is stored in:
- Android: App's internal storage
- iOS: NSUserDefaults

## 📱 Screenshots

| Home | Tasks | Habits | Reflection |
|------|-------|--------|------------|
| Dashboard with today's overview | Task list with filters | Habit tracker with streaks | Daily mood & journaling |

| Goals | Focus | Analytics |
|-------|-------|-----------|
| Goal tracking with milestones | Pomodoro timer | Productivity insights |

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Google Fonts](https://fonts.google.com/) for Poppins and Space Grotesk
- [Iconsax](https://iconsax.io/) for the beautiful icon set
- [GetX](https://pub.dev/packages/get) for the amazing state management

---

Built with 💜 using Flutter
