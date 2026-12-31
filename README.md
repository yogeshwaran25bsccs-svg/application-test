# Chit Track

> **Name of the App:** Chit Track  
> **Platform:** Android & Web (Flutter)  
> **Latest Release:** `v1.0.0` — `apk/chit_track-1.0.0.apk` (48.6 MB)  
> **Status:** Completed & Tested (`flutter analyze` 0 issues, `flutter test` 2/2 passed)

---

## 1. Name of the App

**Chit Track** — An offline-first mobile application designed to simplify the management of chit funds, groups, members, monthly contributions, auctions, payouts, reminders, reports, and local backups.

---

## 2. Parameters

| Parameter | Details |
|---|---|
| **App Name** | Chit Track |
| **Package Name** | `chit_track` |
| **Version** | `1.0.0+1` |
| **Framework** | Flutter `3.50.4` (Dart `3.14.4`) |
| **Target Platforms** | Android (Release APK built), Web |
| **Minimum Android Build** | Android SDK Platform 36, NDK `28.2.13676358`, JDK 17 |
| **State Management** | `ChangeNotifier` (`ChitProvider`) |
| **Local Storage** | `shared_preferences` (JSON serialization with offline backup & restore) |
| **UI Design System** | Material 3 (Light & Dark themes, emerald teal `#0D9488` + warm amber `#F59E0B`) |
| **Currency Format** | Indian Rupee (`₹`) with automatic `L` (lakh) & comma formatting |
| **Navigation** | 4-tab `NavigationBar` (`Home`, `Groups`, `Members`, `Auctions`) |

---

## 3. Sequence of Coding

1. **Data Models (`Source-Code/lib/models/`)** — Created `ChitGroup`, `Member`, `Contribution`, and `Auction` with JSON serialization (`toMap` / `fromMap` / `toJson` / `fromJson`).
2. **Core Logic & Persistence (`Source-Code/lib/services/`)** — Built `ChitCalculator` (commission, dividend per member, winner payout, `₹` formatting) and `StorageService` (offline persistence with seed data, backup export, and JSON restore).
3. **State Management (`Source-Code/lib/providers/`)** — Implemented `ChitProvider` with live auto-calculated metrics (`totalPoolValue`, `collectedThisMonth`, `pendingDues`, `overdueCount`) and full CRUD for groups, members, payments, auctions, and backups.
4. **Theme & App Shell (`Source-Code/lib/theme/`, `app.dart`, `main.dart`)** — Configured Material 3 light/dark themes, animated `SplashScreen` with custom `ChitTrackLogo`, `AuthScreen` (Login & Register), and 4-tab bottom navigation.
5. **Dashboard & Group Management (`Source-Code/lib/screens/`)** — Built `DashboardScreen` (hero balance card, status breakdown, quick actions, active groups, pending collections), `GroupsScreen`, `GroupDetailScreen`, and reusable `create_chit_group_dialog.dart` (create/edit/delete).
6. **Member & Payment Workflows** — Implemented `MembersScreen`, `MemberRegistrationScreen`, `MemberProfileScreen` (monthly contribution details), `RecordPaymentScreen`, and `UnpaidMembersScreen` (with Paid/Pending/Overdue filters and reminder notifications).
7. **Auctions, Payouts, Notifications & Reports** — Added `AuctionsScreen` (with payout turn queue), `PayoutHistoryScreen`, `NotificationsScreen` (with unread badge), `ReportsScreen` (monthly & group-wise breakdown), and `BackupScreen`.
8. **Testing & Release Build** — Updated `widget_test.dart`, verified `flutter analyze` (0 issues) and `flutter test` (2/2 passed), and built `apk/chit_track-1.0.0.apk`.

---

## 4. Technical Aspects

- **Architecture:** Clean separation into `models/`, `services/`, `providers/`, `theme/`, `widgets/`, and `screens/`.
- **Offline-First Storage:** All data is persisted locally via `shared_preferences` and immediately available on launch without requiring internet connectivity.
- **Backup & Restore:** Supports creating timestamped local snapshots, exporting formatted JSON to the clipboard, restoring from the latest snapshot, pasting external JSON backups, and resetting demo data.
- **Automatic Calculations:** Every payment toggle, new contribution, or auction immediately recalculates total collections, pending dues, overdue counts, collection percentage, foreman commission, dividend per member, and winner payout.
- **Quality & Build Verification:**
  - `flutter analyze`: **No issues found**
  - `flutter test`: **2/2 passed** (`ChitCalculator` unit test + `ChitTrackApp` navigation widget test)
  - `flutter build apk --release`: **Succeeded (`48.6 MB`, tree-shaken Material Icons reduced by 99.4%)**

---

## 5. End User Aspects

- **Simple, Modern UI:** Clean emerald teal and warm amber Material 3 interface with light and dark theme toggle.
- **Smooth Onboarding:** Branded animated splash screen followed by Login/Register with form validation and a *Continue as Guest* option.
- **At-a-Glance Tracking:** Home dashboard highlights total pool value, collected amount, pending dues, and color-coded **Paid / Pending / Overdue** badges.
- **Quick One-Tap Actions:** Mark member payments as paid/pending directly from the dashboard, group detail, member profile, or unpaid list.
- **Transparent Auctions & Turns:** Shows eligible members waiting for their payout turn and automatically calculates bid dividends and winner payouts.
- **Actionable Alerts & Reports:** Dedicated notifications screen with unread badge, payment reminder buttons (*Remind* / *Remind All*), and monthly/group-wise collection reports.

---

## 6. Outcomes

- **Functional Deliverable:** Complete, working Flutter mobile app with 13 screens covering the full chit fund lifecycle.
- **Release Artifact:** Built release APK ready for installation at `apk/chit_track-1.0.0.apk` (`50,911,363` bytes).
- **Reliability:** Zero analyzer warnings, passing automated tests, and safe offline persistence with backup/restore.
- **Version Control:** All source code pushed cleanly to `origin/main` (`https://github.com/yogeshwaran25bsccs-svg/application-test.git`).

---

## Getting Started

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
```

### Build & Install Release APK

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\chit_track-1.0.0.apk
adb install -r ..\apk\chit_track-1.0.0.apk
```
