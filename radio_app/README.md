# 📻 Radio Live — Flutter Internet Radio App + Android Widget

A full-featured Flutter internet radio app with an **Android Home Screen Widget** that lets you control playback directly from your home screen — even when the app is closed.

---

## 📱 Screenshots & Features

### App Features
- 🎵 Live streaming radio from 8 curated stations
- ▶️ Background audio playback (continues when app is minimized)
- 🔔 Media notification with controls
- 💜 Beautiful dark UI with animated equalizer

### Android Widget Features
- ▶️ / ⏸ Play/Pause button
- ⏹ Stop button
- 📡 Station name display
- 🖼 Station logo
- ✅ Works even when the app is **completely closed**

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK `>=3.0.0`
- Android SDK 21+ (Android 5.0+)
- Android Studio or VS Code

### 1. Install Dependencies

```bash
cd radio_app
flutter pub get
```

### 2. Run the App

```bash
flutter run
```

---

## 📦 Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `just_audio` | ^0.9.36 | Stream audio playback |
| `audio_service` | ^0.18.12 | Background audio & notification |
| `audio_session` | ^0.1.18 | Audio focus management |
| `provider` | ^6.1.1 | State management |
| `shared_preferences` | ^2.2.2 | Persist last station |
| `cached_network_image` | ^3.3.0 | Station logo caching |
| `home_widget` | ^0.4.1 | Android/iOS widget bridge |

---

## 🏗 Project Structure

```
radio_app/
├── lib/
│   ├── main.dart                    # App entry + AudioService init
│   ├── models/
│   │   └── radio_station.dart       # Station data model
│   ├── services/
│   │   └── audio_handler.dart       # Background audio handler
│   ├── providers/
│   │   └── radio_provider.dart      # State management + widget updates
│   ├── screens/
│   │   └── home_screen.dart         # Main UI screen
│   └── widgets/
│       ├── station_card.dart        # Station list item
│       └── now_playing_bar.dart     # Bottom playback bar
│
└── android/app/src/main/
    ├── AndroidManifest.xml          # App + widget declarations
    ├── java/com/example/radio_app/
    │   ├── MainActivity.kt          # Main activity
    │   └── RadioWidgetProvider.kt   # 🔑 Widget provider (AppWidgetProvider)
    └── res/
        ├── layout/
        │   └── radio_widget_layout.xml  # Widget UI layout
        ├── xml/
        │   ├── radio_widget_info.xml    # Widget metadata
        │   └── network_security_config.xml
        ├── drawable/
        │   ├── widget_background.xml
        │   ├── widget_btn_bg_primary.xml
        │   ├── widget_btn_bg_secondary.xml
        │   ├── ic_widget_play.xml
        │   ├── ic_widget_pause.xml
        │   └── ic_widget_stop.xml
        └── values/
            └── strings.xml
```

---

## 🔧 Android Widget — How It Works

### Architecture

```
Flutter App ←──── home_widget plugin ────→ Android Widget
     │                                           │
     ▼                                           ▼
RadioProvider                          RadioWidgetProvider.kt
  - saves widget data                    - reads widget data
  - calls updateWidget()                 - renders RemoteViews
  - handles playback                     - sends Intent on button click
     │                                           │
     └──────────── SharedPreferences ────────────┘
                  (HomeWidgetPreferences)
```

### Data Flow

1. **Flutter → Widget**: When playback state changes, `RadioProvider._updateWidget()` saves data via `HomeWidget.saveWidgetData()` then triggers `HomeWidget.updateWidget()`.

2. **Widget → Flutter**: When user presses play/pause on widget, `RadioWidgetProvider` sends a broadcast → `HomeWidgetPlugin.sendCallback()` → Flutter's `backgroundCallback()` in `main.dart`.

3. **Widget data keys**:
   - `station_name` — Current station name (String)
   - `station_logo` — Logo URL (String)
   - `is_playing` — Playback state (Boolean)
   - `station_id` — Station ID (String)

---

## 📲 Adding the Widget to Home Screen

### Android Steps:

1. **Long press** on an empty area of your home screen
2. Tap **"Widgets"** at the bottom
3. Find **"Radio Live"** in the widget list
4. **Long press** the widget and drag it to your home screen
5. Release to place it

### Widget Controls:
- **▶️ Button** → Starts/resumes playing the last station
- **⏸ Button** → Pauses playback
- **⏹ Button** → Stops playback completely
- **Tap station name or logo** → Opens the full app

---

## ⚙️ Configuration

### Adding More Radio Stations

Edit `lib/models/radio_station.dart` and add to `sampleStations`:

```dart
const RadioStation(
  id: '9',
  name: 'Your Station Name',
  streamUrl: 'https://your-stream-url.com/stream.mp3',
  logoUrl: 'https://your-logo-url.com/logo.png',
  genre: 'Genre',
  country: 'Country',
),
```

### Changing Package Name

If you change the app package name from `com.example.radio_app`:
1. Update `package` in `AndroidManifest.xml`
2. Update `namespace` in `android/app/build.gradle`
3. Update `qualifiedAndroidName` in `RadioProvider._updateWidget()`
4. Rename the Java/Kotlin package directories

---

## 🔊 Audio Service (Background Playback)

The app uses `audio_service` to run audio in a foreground service, which means:
- ✅ Audio continues when app is minimized
- ✅ Media notification with play/pause controls
- ✅ Lock screen controls
- ✅ Bluetooth headset button support
- ✅ Audio focus management (pauses for calls)

The `RadioAudioHandler` class in `lib/services/audio_handler.dart` extends `BaseAudioHandler` and bridges `just_audio` with the Android media session.

---

## 🐛 Troubleshooting

### Widget not updating?
- Make sure the app has been launched at least once
- Check that `HomeWidget.updateWidget()` is being called with the correct class name
- Verify the widget provider class name matches in `AndroidManifest.xml`

### No audio in background?
- Ensure `FOREGROUND_SERVICE` permission is in manifest
- Check that `audio_service` notification channel is set up correctly

### Stream not playing?
- Verify the stream URL is accessible (some streams are geo-restricted)
- Check `network_security_config.xml` allows HTTP if needed
- Some streams require specific user-agent headers

---

## 📄 License

MIT License — Free to use and modify.
