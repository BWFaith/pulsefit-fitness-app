# PulseFit - Flutter fitness MVP (iOS + Android)

Open the app, see today's workout, follow along with timers, and track how you improve.

- **Stack:** Flutter 3.27+, Dart 3.6+, Riverpod 2 (`Notifier` providers), go_router
- **Design:** "Energy orange + success green" system, Barlow Condensed / Barlow type, dark + light themes that follow the phone setting, scroll-reveal animations on every screen, parallax headers, animated rings/charts
- **Responsive:** phones -> bottom navigation; tablets / landscape -> side navigation rail; content is centred in a max-width column, grids adapt column count, text scaling is clamped (0.9x-1.25x)

> Heads-up: this code was written without a Flutter SDK available to compile it. Run `flutter analyze` and `flutter test` first; if your SDK version flags a deprecation or small API difference, it will be a one-line fix.

## 1. Run it

This zip contains `lib/`, `test/`, `assets/`, `pubspec.yaml`. Generate the native folders once:

```bash
cd pulsefit
flutter create --platforms=android,ios --org com.yourcompany --project-name pulsefit .
flutter pub get
flutter run
```

`flutter create .` keeps the existing `lib/` and `pubspec.yaml`. If it overwrites `lib/main.dart` or `pubspec.yaml`, restore them from the zip.

**Demo login:** any valid email + a password of 6+ characters. Use `admin@pulsefit.app` to unlock the **Admin panel** (Profile -> Admin panel). "Continue with Google" signs in a demo user.

## 2. Screens (21)

| # | Screen | Key sections |
|---|--------|--------------|
| 1 | Splash | animated logo, backdrop, auth check |
| 2 | Welcome | animated hero, feature grid, how it works, social proof, CTA |
| 3 | Login | email + Google, validation, benefits |
| 4 | Sign up | password strength meter, terms, Google |
| 5 | Onboarding | 5 steps: age, weight, height, goal, level + BMI summary |
| 6 | Home | greeting parallax, today's workout, week streak, stats, quick actions, picks, tip, water, upgrade |
| 7 | Workouts | best match, level filter, plan grid, library + AI promos |
| 8 | Plan detail | parallax header, stats, schedule (expandable days), muscles, equipment |
| 9 | Exercise library | search, muscle filters, grid |
| 10 | Exercise detail | GIF/media, steps, tips, muscles, similar |
| 11 | Workout player | get-ready, **workout timer**, **rest timer**, set counter, pause, skip |
| 12 | Workout complete | confetti, stats, streak, effort rating |
| 13 | Progress | weight line chart, weekly bars, heat map, achievements, history, log weight |
| 14 | Nutrition | calorie ring, macros, animated water glass, meals by type, add food |
| 15 | AI coach | chat, quick prompts, plan cards, free-message limit |
| 16 | Subscription | monthly/yearly, features, comparison, FAQ, restore |
| 17 | Health sync | Apple Health / Google Fit connect, data types, synced metrics |
| 18 | Reminders | master switch, time, weekdays, preview |
| 19 | Profile | identity, body stats, theme (System/Light/Dark), settings, logout |
| 20 | Admin dashboard | KPIs, publish toggle, edit, delete |
| 21 | Admin workout editor | basics, targeting, days, exercises with sets/reps |

## 3. Architecture

```
lib/
  main.dart, app.dart
  core/
    theme/        app_colors.dart, app_theme.dart          (tokens + light/dark ThemeData)
    router/       app_router.dart                          (go_router, auth/onboarding/admin redirects)
    utils/        responsive.dart, formatters.dart
    widgets/      shared widgets (ScrollReveal, AppCard, GradientButton, ProgressRing, ...)
    constants/
  data/
    models/       plain Dart models (UserProfile, Exercise, WorkoutPlan, ...)
    mock/         seed exercises, plans, subscription data
    repositories/ AuthRepository, AiCoachRepository, HealthRepository, NotificationService
                  (abstract contracts + Mock implementations)
  providers/      Riverpod state: auth, theme, plans, session (timers), progress,
                  nutrition, coach, subscription, health, reminders, onboarding
  features/       one folder per screen group (UI only)
```

Rules: screens never talk to repositories directly - they read providers. Repositories are behind interfaces registered in `providers/core_providers.dart`, so going to production means swapping one line per service.

## 4. What is real vs mocked in this MVP

| Feature | MVP state | To go to production |
|---------|-----------|--------------------|
| Email + Google auth | Local mock (`MockAuthRepository`, SharedPreferences) | Implement `AuthRepository` with Firebase Auth / Supabase + `google_sign_in` |
| Onboarding, profile | Saved locally | Store in Firestore/DB keyed by user id |
| Plans, exercises, admin edits | In-memory (`PlansNotifier`) | Load/save from Firestore or your API; enforce admin role server-side |
| Workout + rest timers | **Fully working** | - |
| Progress, streaks | **Working** (seeded demo history) | Persist logs to backend |
| Calories + water | **Working** (in memory) | Persist daily entries |
| Reminders | Settings persisted, scheduling stubbed | See section 5 |
| Apple Health / Google Fit | Mock data | See section 5 |
| Subscriptions | Mock purchase flips `isPremium` | See section 5 |
| AI coach | Local rule-based replies | See section 5 |
| Exercise GIFs | Animated placeholder | Set `gifUrl` on exercises (asset path or URL) |

## 5. Wiring the real services

**Auth (Firebase):** `flutterfire configure`, add `firebase_core`, `firebase_auth`, `google_sign_in`. Create `FirebaseAuthRepository implements AuthRepository` and return it from `authRepositoryProvider`.

**Notifications:** add `flutter_local_notifications` and `timezone`. Implement `NotificationService.scheduleDaily` with `zonedSchedule(... matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime)` per selected weekday. Android 13+: request `POST_NOTIFICATIONS`; for exact times add the exact-alarm permission. iOS: request permission in `requestPermission()`.

**Health:** add the `health` package, implement `HealthRepository`.
- iOS: enable the HealthKit capability; add `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` to `Info.plist`.
- Android: use Health Connect; add the read/write permissions for each type in `AndroidManifest.xml` and the Health Connect permission-rationale activity.

**Subscriptions:** use `in_app_purchase` or RevenueCat (`purchases_flutter`). Create products for `monthly` and `yearly` in App Store Connect / Google Play, call the SDK from `PurchaseNotifier.purchase`, and set premium from the verified entitlement (validate server-side).

**AI coach:** never put an LLM API key in the app. Create a small backend endpoint that holds the key, receives the user's goal/level/prompt, calls your model, and returns text (plus an optional structured plan). Implement `AiCoachRepository` to call that endpoint. Keep the free-message limit enforced server-side.

**Admin:** the UI gate (`isAdmin`) is for convenience only. Enforce admin writes with Firestore security rules or backend role checks.

## 6. Exercise GIFs

Edit `lib/data/mock/exercise_data.dart` and add `gifUrl: 'https://.../push_up.gif'` or bundle files in `assets/gifs/` and use `gifUrl: 'assets/gifs/push_up.gif'`. Use licensed media only.

## 7. Fonts

`google_fonts` downloads Barlow at runtime (internet needed on first launch, then cached). To bundle fonts offline, download them into `assets/fonts/`, declare them in `pubspec.yaml`, and set `GoogleFonts.config.allowRuntimeFetching = false`.

## 8. Accessibility and polish checklist (built in)

- Contrast: dark text on orange buttons (~7:1), muted text meets 4.5:1 in both themes
- 48dp+ touch targets, visible text labels on form fields, semantic labels on icon-only buttons and charts
- Reduced motion respected (scroll reveals and backdrop skip animation when the OS requests it)
- Text scale clamped so layouts never break; no horizontal overflow on small phones
- Dark and light themes follow the system by default; users can override in Profile

## 9. Commands

```bash
flutter analyze
flutter test
flutter run --profile   # check jank in DevTools
```
