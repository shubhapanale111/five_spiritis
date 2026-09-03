# Five Spirits — Project Context

**Date:** 02-Sept-2026 (Day 2, 8h)
**Figma (CANONICAL — reference for all future work):** https://www.figma.com/design/VCeHshuvExy5PoapTnDcOH/Projects — file_key `VCeHshuvExy5PoapTnDcOH` — Canvas `Five Spirit` 71 PNGs (docs/figma 10 modules 00-09) + 38 flat icons `assets/applogo/theme_logo_svg.svg + assets/icons/*.svg` (no ic-, no subfolders, flat) + 4 images `assets/images/` (app_logo_dark/light, img-selfie-bg, img-scan-bg)
**Stack:** Flutter 3.22+, Dart 3.x, **flutter_bloc** (no Riverpod), **simple Navigator 1.0** (no GoRouter), MVVM, SOLID, Clean Architecture, `pinput` 4-digit OTP, `geolocator` + `geocoding` (City, Country - Pincode simulation, 10-30m later), `flutter_svg`, `shared_preferences`, `dio`

---

## 1. Product Scope

Five Spirits is a staff/field workforce app (sales, attendance, tasks, finance, profile). Light mode only (#FAF9F8 off-white, maroon #7B1E1E primary, tan #C9A86A accent). No dark theme per requirement. All APIs are **REST** (Dio) with `BaseResponse` inheritance (`response.data` separate).

### User Journey (02-Sept focus: Login + Check-In)
```
Splash (dark-logo/light-logo, 00-branding)
  → Welcome (first-time-login ×3, mobile + random error)
    → Login Request Sent (gps-verification-loading + Employee Name | Mobile | Device Id + OTP 4 pinput)
      → Create Security PIN (create-security-pin, 4 pinput)
        → Enter Security PIN (enter-security-pin, **always first on each launch**) → Dashboard
          → GPS Verification (City, Country - Pincode via geocoding, isWithinRange mock true)
            → Location Permission Dialog (location-permission, allow/deny mock)
              → Selfie Capture (selfie-capture, oval + camera.svg)
                → Attendance Recorded Dialog (attendance-success-popup, check-circle)
                  → Dashboard reflection (Checked In 08:45 AM)
                    → Checkout (check-out-popup → hasPendingTasks? task-not-completed : checked-out-successfully)
```

### Modules (10) — Figma 71
- **00-branding** 2: Splash logos
- **01-auth** 10: Welcome ×3, Create/Enter/Change PIN, Pin Success, Location Permission, GPS Loading, Selfie
- **02-dashboard** 2: Employee Dashboard ×2 (default + checked-in)
- **03-attendance** 6: Success popup, Listing, History, Check-out popup, Checked-out success, Task not completed
- **04-sales** 9: Entry ×4, Product, Scan, Search, Success ×2
- **05-tasks** 10: Details ×5, Submit ×2, Success ×2, Preview Window
- **06-leaderboard-events** 4: Leaderboard ×2, Events, Health Wellness
- **07-profile** 2: Profile Screen, Edit Profile
- **08-finance** 25: Salary Advance (6), Loan (5), Requests, Modals ×6...
- **09-notifications** 1: Notifications

**02-Sept covers:** Module 1 Login (Splash, Location Dialog, Welcome + mobile random error, Request Sent with Employee Name|Mobile|Device Id + OTP 4 pinput validation, Create PIN, Enter PIN always) + Module 2 Check-In (Dashboard 6 sections, Selfie, GPS real City/Country-Pincode, Attendance Dialog, Reflection, Checkout both scenarios, Dashboard UI 6 sections).

---

## 2. Architecture — Bloc + Simple Navigator + MVVM + SOLID

Referred `UNION_AI` (`lib/src/core/widgets/base_screen.dart:1`, `lib/src/models/common/common_response.dart:1`, `lib/src/models/common/common_ws_response.dart:1`) but adapted to **Bloc/MVVM** per spec (no Riverpod/GoRouter).

```
lib/
├── main.dart (BlocProvider, MaterialApp)
├── app.dart (onGenerateRoute, ThemeData light)
├── core/
│   ├── base/
│   │   ├── base_screen.dart (mixin on State<T>, AppLifecycleListener, offline banner, ensures isMounted)
│   │   └── base_response.dart (abstract BaseResponse {bool success; int status; String message;})
│   │       └── api_response.dart (class ApiResponse<T> {T data; fromJson(json['data'])})
│   ├── constants/ (colors #FAF9F8/#7B1E1E, routes simple strings, assets flat)
│   ├── theme/ (AppTheme light only)
│   ├── routing/app_router.dart (simple Map<String, WidgetBuilder> + Navigator.pushNamed, no GoRouter)
│   ├── network/ (dio_client.dart + interceptors, mock)
│   └── widgets/ (PrimaryButton, InputField, Pinput 4-digit, HeaderBar arrow-left.svg, IconCircle, BottomNav home/chart/task/trophy/user.svg)
├── features/
│   ├── splash/ (bloc/view)
│   ├── auth/ (bloc: AuthBloc → UseCase → Repository, view: welcome, mobile, OTP 4 pinput, create/enter PIN, location, selfie, GPS)
│   ├── dashboard/ (bloc/view, 6 sections)
│   └── attendance/ (bloc/view, dialogs, listing/history)
├── data/
│   ├── models/ (LoginResponse extends BaseResponse {User? data}, AttendanceResponse extends BaseResponse, etc. — response.data separate)
│   └── repositories/ (mock + dio, get_it DI)
└── assets/applogo/theme_logo_svg.svg + assets/icons/*.svg (flat, no ic-), assets/images/
```

**SOLID:**
- **SRP:** Each Bloc → one UseCase → one Repository.
- **DIP:** `AuthBloc(this.authUseCase)`, `AuthUseCase(this.repository)` via `get_it`.
- **OCP:** New feature = new Bloc/Route without touching existing.
- **BaseResponse inheritance:** `class LoginResponse extends BaseResponse {String? token; User? user; LoginResponse.fromJson(Map j){super.fromJson(j); data = j['data']!=null ? User.fromJson(j['data']) : null}}` — all REST follow `response.data` separate.

**Bloc vs UNION_AI Riverpod:** UNION_AI uses `flutter_riverpod` + `StateProvider` + `Notifier` (`lib/src/data/providers/session_provider.dart:1`); Five Spirits uses `flutter_bloc` + `Cubit`/`Bloc` + `Equatable` per your 02-Sept spec.

**Routing:** UNION_AI `GoRouter StatefulShellRoute` (`lib/src/core/routing/app_router.dart:448`); Five Spirits simple `onGenerateRoute` + `Navigator.pushNamed` + `MaterialPageRoute`, no shell, simulation guards via Bloc state (e.g. `if !isAuthenticated → Enter PIN`).

**OTP 4-digit:** `pinput: ^5.2.0` — 4 boxes, obscure dots, validation simulation (mock `1234` success, `0000` error shake, attempt limit 3 via `AuthBloc`).

**GPS Pure Simulation:** `geolocator: ^12.0.0` + `geocoding: ^3.0.0` — `Geolocator.getCurrentPosition()` → `placemarkFromCoordinates()` → `City, Country - Pincode` display (e.g. `Mumbai, India - 400001`), `isWithinRange` stub `true` for today, 10-30m gate TODO later with `Geolocator.distanceBetween`.

---

## 3. Common Components (derived from figma .txt specs)

**For 02-Sept Login & Check-In only (from docs/figma/01-auth/auth.txt, 02-dashboard/dashboard.txt, 03-attendance/attendance.txt masters):**
- **App Shell:** `TopBar (bell.svg)`, `BottomNav (home.svg, chart.svg, task.svg, trophy.svg, user.svg)` — 5 tabs
- **Navigation:** `HeaderBar (arrow-left.svg, title)`, `Back` handling
- **Buttons:** `PrimaryButton (maroon pill + arrow-right.svg)`, `SecondaryButton (outline)`, `TextButton (Forgot PIN)`
- **Inputs:** `InputField (mobile +91, keyboardType phone, error random)`, `Pinput (4-digit, pinput, obscure, shake on invalid)`, `Dropdown (chevron-down.svg)`
- **Cards:** `InfoCard (Employee Name|Mobile|Device Id)`, `AttendanceCard (clock.svg, calendar.svg)`, `LocationCard (location.svg + City/Country-Pincode)`, `CameraPreview (oval, corner brackets, camera.svg, img-selfie-bg.png)`
- **Modals/Dialogs:** `SuccessDialog (check-circle.svg tan circle)`, `GuardDialog (alert.svg triangle)`, `CheckOutPopup`, `LocationPermissionDialog (location.svg 80×80 tan circle)`
- **Indicators:** `LoadingIndicator (spinner)`, `StatusBar (time, signal)`

All widgets reference flat `assets/applogo/theme_logo_svg.svg + assets/icons/*.svg` (no `ic-`) and `assets/images/*.png` exactly as in per-PNG `.txt` `ASSETS` section for 90% agentic accuracy.

---

## 4. Assets & Icons

- **Icons flat:** `assets/applogo/theme_logo_svg.svg + assets/icons/*.svg` 38 files (no `ic-`, no subfolders) — 34 needed per `ICON_AUDIT.md` + 4 extras (camera-off, upload-photo/video, theme_logo.svg). Placeholders `ponytail: needed icon` until Figma `429` resets 2026-09-06 or manual SVG export via `MANUAL_DOWNLOAD.md` links `?node-id=2001-xxxx`.
- **Images flat + module:** `assets/images/app_logo_dark.png` (551KB), `app_logo_light.png` (418KB), `01-auth/img-selfie-bg.png` (1.2MB), `04-sales/img-scan-bg.png` (1.0MB) — `docs/` in `.gitignore`.

---

## 5. Simulation Strategy (no API till 5 Sept, end-to-end flow appears complete)

Each Bloc uses `MockRepository` (in-memory `Map`, `SharedPreferences` pending, `get_it`):

- **AuthBloc:** `mobileSubmit(mobile)` → random 50% `Invalid mobile` error for UI cross-check, `sendOTP()` → mock `OTP=1234` (success) / `0000` (error), `verifyOTP(code)` → 3 attempts then lock, `createPIN/verifyPIN` → `SharedPreferences` store, `enterPIN` always first route guard.
- **AttendanceBloc:** `checkIn(city,pincode,selfie)` → `isWithinRange` mock true, `attendanceStore.add(AttendanceRecord)`, `DashboardBloc` listens and reflects `Checked In 08:45 AM` + `check-circle.svg`.
- **CheckoutBloc:** `checkout()` → checks `taskStore.hasIncomplete` (mock `true` 50% for `task-not-completed.png` vs `false` for `checked-out-successfully.png`).

Navigation simulation: `AppRouter.onGenerateRoute` checks `isAuthenticated` (Bloc state) → if not, `Enter Security PIN` initial.

---

## 6. Multiple Agents Reference

Any agent can read:
- `docs/figma/<module>/<safe>.txt` — per screen UI stack + exact `assets/icons/camera.svg` + `THEME CONTEXT` + `Simulation` note + `02-Sept Scope` marker.
- `docs/figma/<module>/<short>.txt` master (e.g. `01-auth/auth.txt`) — 7 sections `MODULE SCOPE | NAVIGATION FLOW | STATE VARIANTS | SHARED WIDGETS | DATA MODELS | ASSETS | SIMULATION LOGIC`.
- This `project_context.md` for architecture, flow, patterns.
- `MANUAL_DOWNLOAD.md` (icons/images only, flat, with Figma `?node-id` links).

All `docs/` is `.gitignore`'d — agents read local but not committed.

