# FocusFlow ADHD — Android App

A calming, ADHD-friendly daily routine & productivity app built with Flutter.

---

## 🚀 Get Your APK via GitHub Actions (No local setup needed)

### Step 1 — Create a GitHub account
Go to https://github.com and sign up (free).

### Step 2 — Create a new repository
1. Click the **+** button → **New repository**
2. Name it: `focusflow-adhd`
3. Set to **Public**
4. Click **Create repository**

### Step 3 — Upload this project
Option A — Using GitHub website (easiest):
1. On your new repo page, click **uploading an existing file**
2. Drag and drop ALL files from this folder
3. Click **Commit changes**

Option B — Using Git (if installed):
```bash
cd focusflow
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/focusflow-adhd.git
git push -u origin main
```

### Step 4 — Watch the build
1. Go to your repo on GitHub
2. Click the **Actions** tab
3. You'll see "Build FocusFlow APK" running
4. Wait ~5-8 minutes for it to complete ✅

### Step 5 — Download your APK
**Option A — From Artifacts:**
1. Click the completed workflow run
2. Scroll to **Artifacts** at the bottom
3. Click **focusflow-release-apk** to download

**Option B — From Releases:**
After the first successful build, go to the **Releases** section of your repo.
The APK is attached automatically.

### Step 6 — Install on Android
1. Send the APK to your phone (WhatsApp, email, Google Drive, etc.)
2. Open the APK on your phone
3. If prompted: **Settings → Install unknown apps → Allow**
4. Install and enjoy! 🎉

---

## App Features

### 3 Daily Sessions
- 🌅 **Morning** (6–10 AM) — 12 hygiene & self-care tasks
- 💼 **Office** (10 AM–6 PM) — Task manager with priority levels
- 🌙 **Evening** (6–11 PM) — 15 wind-down & prep tasks

### ADHD-Specific Design
- ✅ Large checkboxes with confetti animations
- 🎯 Rescue Mode — shows only 3 tasks + breathing animation
- 🔥 Streak tracking + XP system
- ⏱ Pomodoro focus timer (25/5/15 min)
- 📊 Daily stats & mood tracking
- 🌙 Dark mode support
- 📱 100% offline — no account needed

### Technical Stack
- Flutter 3.19 (Dart)
- Hive (local database)
- Provider (state management)
- flutter_local_notifications
- confetti package

---

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   ├── task_model.dart          # Task data model
│   └── task_model.g.dart        # Hive generated adapter
├── providers/
│   └── app_provider.dart        # All app state & business logic
├── screens/
│   ├── splash_screen.dart
│   ├── home_screen.dart         # Dashboard
│   ├── morning_screen.dart
│   ├── office_screen.dart       # With add-task form
│   ├── evening_screen.dart      # With sleep countdown & reflection
│   ├── focus_timer_screen.dart  # Pomodoro timer
│   └── stats_screen.dart
└── widgets/
    ├── task_list_screen.dart    # Reusable task list
    └── rescue_mode_sheet.dart   # Overwhelm rescue modal
```

---

## Build Locally (Optional)

```bash
# Install Flutter: https://flutter.dev/docs/get-started/install
flutter pub get
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

---

## Troubleshooting

**Build fails with "Gradle error"**
→ The workflow uses Java 17 + Gradle 8.3, which should work automatically.

**"App not installed" on Android**
→ Enable "Install from unknown sources" in your Android Settings → Apps → Special access.

**Tasks reset after restart**
→ Normal for first install — Hive seeds default tasks on first launch only.
