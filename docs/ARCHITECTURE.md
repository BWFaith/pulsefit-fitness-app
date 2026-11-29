# Architecture notes

## State flow
UI (ConsumerWidget) -> providers (Notifier) -> repositories (interfaces) -> data sources.

## Navigation and guards (core/router/app_router.dart)
- `unknown` auth -> stays on splash
- signed out -> only splash/welcome/login/signup allowed
- signed in but onboarding incomplete -> forced to /onboarding
- signed in + onboarded -> auth pages redirect to /home
- /admin/* requires `user.isAdmin`
The router listens to `authProvider`, so login/logout/onboarding completion navigate automatically.

## Workout session (providers/session_provider.dart)
Phases: ready (5s) -> work -> rest -> work ... -> finished.
- Timed sets count down and advance automatically.
- Rep sets show reps; the user taps "Set done".
- Rest can be extended (+15s) or skipped.
- On finish, a `WorkoutLog` is written to `progressProvider` (streaks, charts update).

## Scroll animations
`ScrollReveal` attaches to the nearest Scrollable position, reveals once when the child's top crosses 94% of the viewport height, and respects reduced-motion. `ScrollFadeHeader` gives parallax/fade driven by a ScrollController. Detail screens use SliverAppBar parallax.

## Responsive strategy
- `SliverResponsive` / `SliverBox`: centre content in a max-width column.
- Grids use `mainAxisExtent` + column counts from available width.
- `ShellScaffold`: NavigationBar < 720dp, NavigationRail >= 720dp.
