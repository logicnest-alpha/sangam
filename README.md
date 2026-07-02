# 🍃 Sangam — Community Action Platform

Sangam is a high-fidelity, premium Flutter application designed to coordinate local volunteer campaigns, map ecological hotspots (garbage piles, waterlogging, NGO circles), and track individual community impact rewards.

---

## ✨ Features

- **🍃 Dynamic Impact Feed**: Browse active volunteer campaigns with categorized filters (Cleanups, Tree Planting, Civic Action) and real-time query searching.
- **🗺️ Interactive Smart Maps**: Tap anywhere on the map to drop coordinate pins and immediately launch a pre-filled campaign creation form at that specific location.
- **✅ "What to Do" Checklists**: View interactive action checklists inside campaign details, allowing volunteers to check off steps (fading and striking out completed items in real time).
- **💬 Inline Group Chats**: Coordinate actions instantly inside group chat channels tied to specific initiatives.
- **🏆 XP & Leveling Systems**: Earn +200 XP for every campaign. Track your volunteer level, progression bar metrics, hours spent, and rating dynamically from your dashboard.
- **🎨 Premium Visuals**: Features emerald theme palettes, dark modes, hero photo transitions, scrolling sliver bars, and animated splash screens.

---

## 🛠️ Tech Stack

- **Framework**: Flutter SDK (iOS, Android, Windows, Web)
- **State Management**: Flutter Riverpod (`StateNotifierProvider`)
- **Backend & Authentication**: Supabase client integration
- **Mapping APIs**: OpenStreetMap tiles via `flutter_map` and `latlong2`

---

## 📂 Project Directory Structure

```
lib/
 ├── app/                      # App bootstrap and theme configurations
 ├── core/
 │    └── supabase/            # Supabase initialization client & providers
 ├── features/
 │    ├── auth/                # Sign In, Sign Up, and animated Auth Gate
 │    ├── campaign/            # Campaigns lists, creation form, and details
 │    ├── chat/                # Initiative-level group chat channels
 │    ├── community/           # Volunteer XP progress cards and joined lists
 │    ├── home/                # Welcome cards, search filters, and highlights
 │    ├── map/                 # Interactive OpenStreetMap and custom markers
 │    └── profile/             # Impact dashboards, hours counters, and edit forms
 └── main.dart                 # Application entry point
```

---

## 🚀 Getting Started

### 1. Prerequisites
Ensure you have the Flutter SDK configured on your machine.
Verify your configuration by running:
```powershell
flutter doctor
```

### 2. Install Dependencies
Get all library dependencies linked:
```powershell
flutter pub get
```

### 3. Run Locally

- **Windows Desktop (Recommended)**:
  Double-click `run.bat` at the project root, or execute:
  ```powershell
  flutter run -d windows
  ```
- **Web App**:
  To launch in the browser:
  ```powershell
  flutter run -d chrome
  ```
- **Android Mobile**:
  To compile and debug on an emulator or plugged phone:
  ```powershell
  flutter run -d android
  ```

---

## 📦 How to Distribute & Package

### Build Windows Desktop Releases
Build release executables:
```powershell
flutter build windows --release
```
Your compiled app files will be located in:
`build\windows\x64\runner\Release`

### Build Android APK
Compile release installer packages:
```powershell
flutter build apk --release
```
Your ready-to-share installer file will be located at:
`build\app\outputs\flutter-apk\app-release.apk`
