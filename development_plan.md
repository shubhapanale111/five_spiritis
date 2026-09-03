# Five Spirits — Development Plan (5 Days, Pure UI + Simulation, 8h/day)

**Project:** Five Spirits — Flutter, Bloc, Simple Navigator, MVVM, SOLID, `pinput` 4-digit, `geolocator` pure simulation
**Figma (CANONICAL — reference for all future work):** https://www.figma.com/design/VCeHshuvExy5PoapTnDcOH/Projects
**Figma:** 71 PNGs docs/figma, 38 flat icons assets/icons/*.svg, 4 images assets/images/
**Sheet:** `docs/5-Sprits Development-Vishwet.xlsx:Mobile App` MOB-001…020 (5.0d =40h) — also `docs/5-Sprits Development.xlsx`

---

## Timeline 1–5 Sept (8h/day)

### 1 Sept — Initial Script (2-3h, 0.5d + 0.5d) — DONE
- **MOB-001 Figma Synchronization (0.25d):** `write script → docs/figma` 71 PNGs @2x, deduplicated kebab names, `00-branding`→`09-notifications` systematic modules. Status: ✅ 48 API +20 manual +3 new (71) — `_manifest.json` 71.
- **MOB-002 Asset Consolidation (0.25d):** `assets/icons/*.svg` flat 38 (no ic-, no subfolders), `assets/images/` 4 (app_logo_*, img-selfie-bg, img-scan-bg). Filtered from 48→34 + 9 missing per `ICON_AUDIT.md`.
- **MOB-003 Screen Specification (0.25d):** `.txt` per PNG (71) + master per module (10) with `┌─┐ SCREEN/MODULE/SIZE → ASCII LAYOUT → UI STACK (top→bottom) → WIDGETS USED → ASSETS (exact flat icons) → THEME CONTEXT → Simulation` — enables 90% agentic accuracy. **Generated via /tmp/generate_txt.py** — each `.txt` references `assets/icons/camera.svg` flat.
- **MOB-004 Agentic Workflow Setup (0.25d):** `docs/` in `.gitignore`, `*.xlsx` ignored, simulation asset registry hooks.

**Clearance:** `docs/figma/*.txt` 91 files (71+20 masters), `MANUAL_DOWNLOAD.md` icons/images only, `ICON_AUDIT.md` filtered 34.

---

### 2 Sept — TODAY (8h) — Login + Check-In + Foundation
**Hours 0-2: Txt Specs & Context (must before UI)**
- Verify `docs/figma/01-auth/*.txt` 10, `02-dashboard/*.txt` 2, `03-attendance/*.txt` 6 + masters `01-auth/auth.txt`, `02-dashboard/dashboard.txt`, `03-attendance/attendance.txt` — all reference `assets/icons/*.svg` flat and `02-Sept Scope` marker.
- `project_context.md` (this file) — architecture, flow, patterns for multi-agent.

**Hours 2-3: Scaffold (0.5d)**
- `flutter create .` → `pubspec.yaml` (`flutter_bloc`, `equatable`, `dio`, `flutter_svg`, `pinput`, `shared_preferences`, `geolocator`, `geocoding`)
- `lib/core/base/base_screen.dart` (Bloc lifecycle), `base_response.dart` (`BaseResponse` → `LoginResponse extends BaseResponse {User? data}`), `core/routing/app_router.dart` (simple `onGenerateRoute`), `core/theme`, `core/widgets` (BaseScreen, PrimaryButton, Pinput 4-digit)

**Hours 3-5: Module 1 Login (0.5d)**
- **Splash** (`00-branding/dark-logo.png`) — `logo-dark.svg` centered
- **Location Required Permission - Dialog** (`location-permission.png` — `location.svg` tan circle, Enable/Maybe Later, mock allow/deny)
- **Welcome Screen** (`first-time-login.png` ×3 — mobile `+91` InputField, random 50% error simulation via `AuthBloc` for UI cross-check)
- **Login Request Sent** (`first-time-login-3.png` / `gps-verification-loading.png` — `Employee Name | Mobile | Device Id` card + OTP 4 `pinput` preview, loading)
- **OTP fields** (`pinput` 4-digit, `1234` success / `0000` error shake, attempt limit 3 via Bloc, UI-level verification cases)
- **Create Security PIN** (`create-security-pin.png` 4 pinput)
- **Enter Security PIN** (`enter-security-pin.png` — always first on each launch, Bloc guard `isAuthenticated`)

**Hours 5-8: Module 2 Check-In Flow (0.5d)**
- **Dashboard** (`employee-dashboard.png` ×2 — Top Profile `RS` + `bell.svg`, Check in `clock.svg`, Today's Events `star/cake.svg`, Latest Announcements `chat.svg`, Task & Incentives Grid `task/trophy.svg`, Performance Leaderboard `trophy.svg`, Bottom Nav `home/chart/task/trophy/user.svg` — reflection via `AttendanceBloc` → `DashboardBloc`)
- **Selfie Capture** (`selfie-capture.png` — `camera.svg` oval + corners, `img-selfie-bg.png` placeholder, mock capture)
- **GPS Verification** (`gps-verification-loading.png` — `geolocator` + `geocoding` → `City, Country - Pincode` display, `isWithinRange` mock true, 10-30m TODO later)
- **Attendance Recorded Dialog** (`attendance-success-popup.png` — `check-circle.svg`)
- **Check In Reflection** (Dashboard `Checked In 08:45 AM` state)
- **Checkout** (`check-out-popup.png` → `hasPendingTasks` mock ? `task-not-completed.png` `alert.svg` : `checked-out-successfully.png` `check-circle.svg`)
- **Dashboard UI 6 sections** as above — each as `Container`/`Card` with flat icons

**Simulation (no API):** `MockAuthRepository`, `MockAttendanceRepository` (in-memory `Map`, `SharedPreferences`), `MockTaskStore.hasIncomplete` for checkout branching, `Geolocator` pure simulation City/Country-Pincode.

**Test Cases Today:**
- Mobile random error 50% shows `Invalid mobile` below InputField
- OTP `1234` → success, `0000` → shake + `Invalid OTP` + 3 attempts lock
- PIN `create` vs `enter` mismatch → error
- Location deny → stays dialog, allow → shows City/Country-Pincode
- Checkout with `hasPendingTasks=true` → `task-not-completed` else `checked-out-successfully`

---

### 3 Sept — Sales and Account Pages (1.0d)
- **MOB-011 Product Listing (0.25d):** `04-sales/employee-sales-entry*.png` ×4 + card display, simulation catalog
- **MOB-012 Discovery and Capture (0.25d):** `search-product.png` (`search.svg`), `scan-barcode.png` (`barcode.svg` + `flash.svg`), product detail + cart mock
- **MOB-013 Transaction Confirmation (0.25d):** `sales-success-popup*.png` ×2 mock transaction
- **MOB-014 Profile Experience (0.25d):** `07-profile/profile-screen.png` (8 rows user/key/wallet/heart/logout), `edit-employee-profile.png` + mock user store
*Also `09-notifications` if time — `employee-notifications.png` (trash/file-text)*

---

### 4 Sept — Finance Based Screens (1.0d) — 25 screens heaviest
- **MOB-015 Salary Advance Request (0.25d):** `request-salary-advance.png` + dropdowns `salary-request-dropdowns.png`
- **MOB-016 Salary Status Tracking (0.25d):** `salary-advance-status*.png` ×6 timeline + modals + local request store
- **MOB-017 Employee Loan Request (0.25d):** `request-employee-loan*.png` ×2
- **MOB-018 Loan Tracking and Requests (0.25d):** `loan-request*.png` ×5, `my-requests.png`, `popup-modal*.png` ×6 with mock loan service

---

### 5 Sept — Tasks Create and Entire Tracking + Connected (1.0d)
- **MOB-019 Assignment and Submission (0.25d):** `task-details*.png` ×5 (Pending/In Review…), `submit-completion*.png` ×2, `High Priority !` (alert.svg)
- **MOB-020 Tracking and Connected Flow (0.25d):** `completion-submitted*.png` ×2, `uploaded-file-preview-window.png` media grid + `06-leaderboard` (trophy/star), `events` (star/cake), `health-wellness`, `09-notifications` (trash/file-text) + end-to-end simulation for complete connected flow without API (in-memory stores, navigation, local persistence) — so less effort for Flutter API integration later

---

## Common Components to Build Today (for 90% accuracy)
- **Base:** `BaseScreen` (Bloc lifecycle), `BaseResponse` inheritance, `AppRouter` simple, `AppTheme` light #FAF9F8
- **Widgets:** `TopBar (bell)`, `BottomNav (5 tabs)`, `HeaderBar (arrow-left)`, `PrimaryButton (arrow-right)`, `InputField (mobile +91)`, `Pinput 4-digit (pinput)`, `InfoCard (Employee|Mobile|Device)`, `IconCircle (location/check-circle/alert/camera)`, `LocationCard (City/Country-Pincode)`, `CameraPreview (oval)`, `LoadingIndicator`, `SuccessDialog`, `GuardDialog`
- **Icons flat:** `assets/icons/*.svg` 38 (no ic-) — e.g. `camera.svg`, `location.svg`, `check-circle.svg`, `alert.svg`, `arrow-left.svg`
- **State:** `AuthBloc` (mobile/OTP/PIN/location), `AttendanceBloc` (checkIn, GPS City/Country-Pincode), `DashboardBloc` (reflection), `CheckoutBloc` (hasPendingTasks)

---

## Clearance Tracking (till UI only, no API)
- [x] 1 Sept: Figma sync 71, assets flat, 92 .txt specs (71 screens + 21 masters)
- [ ] 2 Sept: Foundation + Login (Splash, Location Dialog, Welcome mobile random error, Request Sent, OTP 4 pinput, Create/Enter PIN) + Check-In (Dashboard 6 sections, Selfie, GPS City/Country-Pincode, Attendance Dialog, Reflection, Checkout both)
- [ ] 3 Sept: Sales + Account
- [ ] 4 Sept: Finance (Salary/Loan)
- [ ] 5 Sept: Tasks + Connected (less API effort later)

**Verification per module:** `find docs/figma -name "*.txt" | wc -l` (=91), `find assets/icons -name "*.svg" | wc -l` (=38 flat), `grep -l "ponytail: needed icon"` → pending exact SVG after 2026-09-06 (manual SVG via MANUAL_DOWNLOAD.md links).

