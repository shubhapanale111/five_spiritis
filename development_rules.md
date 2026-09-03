# Development Rules — Five Spirits

> Every agent, every file, every session must follow these rules. `AppStrings` + `PText` are mandatory. Violations will be caught in review.

## 1. Strings — AppStrings only
- **Never hardcode UI text.** Every visible string must live in `lib/core/constants/app_strings.dart` as `static const String`.
- Reference via `AppStrings.xxx` everywhere (`Text(AppStrings.xxx)` is forbidden — use `PText`).
- Naming: `camelCase`, grouped by feature (`// Auth - ...`, `// Dashboard - ...`). Reuse existing keys before adding new ones.
- On adding a new string, add it to `AppStrings` first, then use it in widget.

## 2. Text Rendering — PText.level mandatory
- **Never use raw `Text` for UI labels/strings.** Always use `lib/core/utils/p_text.dart` → `PText.<level>`.
- **Always use named constructor:** `PText.title(AppStrings.xxx)`, `PText.subTitle(AppStrings.xxx)`, `PText.small(AppStrings.xxx)`, `PText.label(...)`, `PText.heading1(...)`, `PText.caption(...)`, etc. **Forbidden:** `PText(AppStrings.xxx, level: AppFontLevel.title)` or `Text(AppStrings.xxx)`.
- Example: `const PText.title(AppStrings.biometricValidation, fontWeight: FontWeight.w700)` not `PText(AppStrings.biometricValidation, level: AppFontLevel.title)`.
- For dynamic data (e.g. city name from API), still `PText.subTitle('Mumbai, India - 400001')` via named constructor.
- `Text` is allowed only inside `PText` implementation or for `TextField` internals — never for labels, titles, buttons, dialogs.

## 3. Typography — AppFont only
- All sizing/weight via `lib/core/theme/app_font.dart` → `AppFontLevel` + `AppFont.of()`.
- Never use raw `fontSize: 16`, `fontWeight: FontWeight.w600` outside `AppFont`.
- Font families via `AppFontFamily` (`Outfit`, `Unbounded`) — light mode only.

## 4. Colors — AppColors only
- No raw `Color(0xFF...)` in widgets. Use `lib/core/constants/app_colors.dart` (`AppColors.primary`, `scaffold`, `textDark`, etc.).
- Light theme `#FAF9F8` only, no dark theme.

## 5. Icons & Assets — Flat, via AppAssets
- All icons flat in `assets/icons/*.svg` (no `ic-`, no subfolders). Reference via `lib/core/constants/app_assets.dart` (`AppAssets.xxx`) or `AppAssets.icon('name')`.
- **No `colorFilter` on `SvgPicture.asset`** — icons are already in desired figma colors. Only `lib/core/widgets/app_header.dart` BottomNav keeps `colorFilter` for active/inactive tint (`primary` vs `textGrey`). All other `SvgPicture.asset` must be without `colorFilter`.
- No new asset without a Figma source. Audit via `docs/ICON_AUDIT.md`.
- Images via `assets/images/` and `AppAssets` constant.

## 6. Widgets — Reuse existing
- Reuse `PrimaryButton` (`lib/core/widgets/primary_button.dart`), `CommonAppBar`, `AppHeader`, `AppCards`, `AppLoading`, `LocationPermissionDialog` — do not duplicate.
- Icons in buttons via `icon: AppAssets.xxx` prop, not inline `SvgPicture` unless custom slot.

## 7. State & Routing
- State: `flutter_bloc` + `Equatable` only. No Riverpod/GoRouter.
- Routing: `lib/core/routing/app_router.dart` simple `onGenerateRoute` + `Navigator.pushNamed`. No new router libs.
- **Splash / PIN flow:** `AppRoutes.splash = '/'` → `SplashScreen` (scaffold `#FAF9F6` + `theme_logo` centered) checks `SharedPreferences.getString('pin')`; if exists → `enterPin`, else → `welcome`. After `PinCreated` → `dashboard`, next launch always lands on `enterPin` (not `welcome`). No auto-login bypass.
- **System splash:** `android/app/src/main/res/drawable(-v21)/launch_background.xml` → `#FAF9F6` + `@drawable/theme_logo` centered; `ios/Runner/Base.lproj/LaunchScreen.storyboard` background `#FAF9F6`, `LaunchImage` centered. Flutter `SplashScreen` also `#FAF9F6` + `theme_logo`.
- Simulation: `MockRepository` + `SharedPreferences` + `get_it` till API integration (5 Sept). Preserve `BaseResponse` → `LoginResponse extends BaseResponse {User? data}`.

## 8. Code Quality
- `analysis_options.yaml` + `flutter_lints` pass with zero `flutter analyze` errors.
- Check before commit: `flutter analyze --no-pub` and `find assets/icons -name "*.svg" | wc -l` (38 flat).

## 9. Enforcement
- Every PR must grep for violations:
  - `grep -rn "Text(" lib --include="*.dart" | grep -v "PText"` should return 0 for label strings.
  - `grep -rn "'[^']*'" lib/core/constants/app_strings.dart` confirms strings are centralized.
- If a raw `Text("...")` or hardcoded `"..."` is found in a widget, move it to `AppStrings` and wrap with `PText`.

## 10. Figma Canonical
- Source: https://www.figma.com/design/VCeHshuvExy5PoapTnDcOH/Projects — specs per screen in `docs/figma/<module>/*.txt`. `assets/icons/*.svg` mapping is exact per `.txt` `ASSETS` section.
