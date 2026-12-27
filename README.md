<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f2027,100:00c6ff&height=200&section=header&text=GymRoom&fontSize=70&fontColor=ffffff&desc=Train%20together.%20Compete.%20Improve.&descAlignY=72" width="100%" alt="GymRoom banner" />

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-DD2C00?style=for-the-badge&logo=firebase&logoColor=white)
![Languages](https://img.shields.io/badge/Arabic%20%7C%20English-00C6FF?style=for-the-badge)

**A social fitness app: join your squad's room, plan workouts, chat and climb the leaderboard.**

[Features](#-features) • [Tech Stack](#️-tech-stack) • [Getting Started](#-getting-started) • [Build](#-build)

</div>

---

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### 👥 Squad Rooms
Invite codes, admin and member roles, shared schedules and workout proposals.

</td>
<td width="50%" valign="top">

### 🏆 Leaderboard
Check-in **+10** · Personal record **+25** · Message **+1**

</td>
</tr>
<tr>
<td valign="top">

### 💬 Room Chat
Stay in touch with your squad inside the room.

</td>
<td valign="top">

### 🤖 AI Coach
Built-in offline replies, plus optional Google Gemini with your own API key.

</td>
</tr>
<tr>
<td valign="top">

### 📚 Exercise Library
Curated exercises and data from the [wger](https://wger.de) API.

</td>
<td valign="top">

### 📝 Personal Workouts
Build your own training plans.

</td>
</tr>
<tr>
<td valign="top">

### 📈 Weight & Nutrition
Weight log, calorie and macro targets, and food logging.

</td>
<td valign="top">

### 🧮 Gym Calculators
One-rep max (1RM) and barbell plate calculator.

</td>
</tr>
</table>

🌙 Dark neon-blue interface · 🌍 Arabic and English · 🔐 Email and password sign-in

## 🔄 How It Works

```mermaid
flowchart LR
    A[Sign up] --> B[Create or join a room]
    B --> C[Plan workouts]
    C --> D[Train and check in]
    D --> E[Climb the leaderboard]
```

## 🛠️ Tech Stack

| Area | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State management | Provider |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Profile images | Cloudinary |
| External APIs | wger, Google Gemini (optional) |
| CI | GitHub Actions (unsigned iOS build) |

## 📁 Project Structure

```text
lib/
├── data/        # Curated exercises and food database
├── l10n/        # Arabic and English strings
├── models/      # Data models
├── providers/   # App state
├── screens/     # UI, grouped by feature
├── services/    # Firebase and API logic
├── theme/       # Colors and styling
├── widgets/     # Reusable components
└── main.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Android Studio or VS Code
- An Android emulator or physical device
- A Firebase project with Authentication (Email/Password) and Cloud Firestore enabled

### Installation

```bash
git clone https://github.com/ahmedsalahghareeb101/GymRoom.git
cd GymRoom
flutter pub get
flutter run
```

### Firebase setup
To use your own Firebase project, run `flutterfire configure`, then deploy the security rules:

```bash
firebase deploy --only firestore:rules
```

## 📦 Build

**Android APK**

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

**iOS**

The **Build iOS IPA** workflow runs on every push to `main` and can also be started from the **Actions** tab. It produces an unsigned IPA, which must be signed before it can be installed on a device.

## 📄 License

Developed as an academic project for a Mobile Programming course.

---

<div align="center">

**Built with 💙 using Flutter**

</div>
