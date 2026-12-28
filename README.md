<p align="center">
  <img src="docs/assets/tazk-banner.png" alt="Tazk: tasks, habits and focus in one calm place" width="820">
</p>

<p align="center">
  <img src="docs/assets/otter-wave.gif" alt="Tazk mascot waving" width="104">
</p>

<h3 align="center">Tasks, habits, and focus in one calm daily workspace.</h3>

<p align="center">
  Offline-first Android app. No account, no ads, no cloud.
</p>

<p align="center">
  <a href="https://tazk-manager-mfdu.vercel.app"><img alt="Download" src="https://img.shields.io/badge/Download-APK-4A5A44?style=flat-square&logo=android&logoColor=white"></a>
  <a href="https://github.com/MuhammadFaza-DU/Tazk-Android-App/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/MuhammadFaza-DU/Tazk-Android-App/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Version" src="https://img.shields.io/badge/version-2.7.1-4A5A44?style=flat-square">
  <img alt="Min SDK" src="https://img.shields.io/badge/Android-10%2B-4A5A44?style=flat-square&logo=android&logoColor=white">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white">
  <img alt="License" src="https://img.shields.io/badge/License-MIT-C97B5A?style=flat-square">
</p>

<p align="center">
  <a href="https://tazk-manager-mfdu.vercel.app">Website</a> ·
  <a href="https://tazk-manager-mfdu.vercel.app/privasi/">Privacy</a> ·
  <a href="CHECKPOINTS.md">Status</a> ·
  <a href="DESIGN.md">Design system</a> ·
  <a href="docs/LESSONS.md">Lessons</a>
</p>

---

## Screenshots

<p align="center">
  <img src="docs/assets/screens/home.webp" alt="Home: level card, today's tasks and habits" width="156">
  <img src="docs/assets/screens/habits.webp" alt="Habits: the week, progress for the day, and a list to check off" width="156">
  <img src="docs/assets/screens/pomodoro.webp" alt="Pomodoro: focus timer linked to a habit" width="156">
  <img src="docs/assets/screens/money.webp" alt="Money: what is left, income, expenses, and entries by day" width="156">
  <img src="docs/assets/screens/stats.webp" alt="Statistics: completion rate, focus time, XP, and habit heatmap" width="156">
</p>

<p align="center">
  <sub>Version 2.7.1 with sample data. Light theme, English.</sub>
</p>

---

## What it does

Tazk covers the short daily check-in: see what matters today, tick it off, keep a habit streak alive, run a focus session, and stop. Everything lives in a local SQLite database on the phone.

| Area | What you get |
|---|---|
| **Tasks** | Grouped into late, today, tomorrow, and later, with their own search. Priority (high 15 / medium 10 / low 5 XP), date, time, location, subtasks you can drag into order and that can auto-complete the parent. Swipe right to complete, left to delete with Undo |
| **Habits** | Daily, chosen weekdays, every few days, or monthly, with a start date. A day view and a list of all habits grouped by schedule. Remove one day or everything from that day on |
| **Pomodoro** | 15/25/45/60 minute presets, editable durations (1 to 180 minutes), optional habit link. A session is recorded even when the app is closed |
| **Calendar** | Tasks and habits in one view, with a per-day detail panel |
| **Money** | Income, expenses, and what is left, with your own categories, a recap for any month, a six-month chart, and a search across all months. Whole rupiah, one ledger |
| **Statistics** | Completion rate, focus minutes, XP per period, a 13×7 habit heatmap, and one insight line. A metric with no data shows a dash, never a fake zero |
| **Gamification** | XP, levels, streaks, freezes, badges, cosmetic unlocks |
| **Reminders** | Tasks, habits, streak warnings, and finished focus sessions |
| **Widgets** | Five home screen variants with scrollable lists, plus a quick-add button for money. All follow the app theme |
| **Backup** | JSON export and import with a SHA-256 checksum, and a reminder on Home after 30 days without one |
| **Languages** | Indonesian and English, chosen during onboarding |
| **Update check** | Manual, from Settings. No background polling |

---

## Install

The app is distributed as a signed APK, not through the Play Store.

| | |
|---|---|
| Package | `com.tazk.tazk` |
| Version | `2.7.1` |
| Min SDK | `29` (Android 10) |
| Target SDK | `36` |
| Size | 56 MB (arm + arm64, single APK) |
| Signing | release keystore, per-ABI split builds also available |

**[Download from the website](https://tazk-manager-mfdu.vercel.app)** and check the SHA-256 shown on that page against the file you received.

On the phone: open the APK, and allow install from the browser or file manager when asked. Tazk Dev builds install next to it. Coming from 2.5.1 or later, install over the current app and your data stays. Tazk 2.0.1 and older were signed with a different key, so they have to be uninstalled first. Uninstalling deletes the data: export a backup from Settings before you do, then restore it in the new version. The website has the [step-by-step guide](https://tazk-manager-mfdu.vercel.app/en/#pindah).

---

## Privacy

Tazk stores everything on the device and asks for as little as possible.

| Permission | Why |
|---|---|
| Notifications | Reminders for tasks, habits, streaks, focus sessions |
| Exact alarm | Fire reminders on time instead of within a window |
| Boot completed | Re-arm reminders after a reboot |
| Battery optimisation exemption | Optional. Only affects whether widget taps are deferred while the app is idle |

What it does not do:

- No account, no sign-in, no analytics, no ads, no telemetry.
- No camera, microphone, location, or storage permission.
- **One network request exists**: the manual update check fetches `version.json` from this project's own landing page. It sends nothing about you and runs only when you tap that row.

Full text: [privacy page](https://tazk-manager-mfdu.vercel.app/privasi/).

---

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter 3.50.4 / Dart 3.14.4 |
| State | Riverpod 2.6 |
| Storage | Drift + SQLite, schema v12, every migration covered by a test |
| Notifications | flutter_local_notifications + timezone, exact alarms |
| Widgets | home_widget + Kotlin RemoteViewsService, own broadcast receiver for taps |
| Calendar | table_calendar |
| Backup | JSON + canonical SHA-256, share_plus and file_selector |
| Landing | Astro 7 on Vercel, gated for contrast, overflow, and page weight |

---

## Project layout

```text
lib/
  core/           theme tokens, shared widgets, motion, update service
  data/           Drift database, tables, repositories, models
  features/       home, tasks, habits, money, calendar, pomodoro, stats, profile, settings
  providers/      Riverpod wiring
  notifications/  scheduling and channels
  background/     midnight day rollover
  widgets/        widget push service
  l10n/           Indonesian and English ARB files
android/app/src/main/
  kotlin/         widget providers, RemoteViews factory, tap receiver
  res/layout/     widget layouts (RemoteViews-safe tags only)
landing/          Astro site: download page, privacy, version.json
docs/             STATUS, LESSONS, plans, artifacts
```

---

## Development

Prerequisites: Flutter SDK, Android SDK, JDK 17.

```bash
flutter pub get
dart analyze                          # must report 0 issues
flutter test                          # must be all green
flutter build apk --release --flavor prod --split-per-abi
```

Without `--flavor`, builds produce **Tazk Dev** (`com.tazk.tazk.dev`), a debug-signed copy that installs next to the released app.

Release signing reads `android/key.properties`, which points to the keystore outside this repository. Never commit either of them.

Landing page:

```bash
cd landing
npm install
npm run dev
npm run check:gates    # contrast, overflow, reduced motion, page weight
```

README artwork is generated from the real source images, so it never drifts:

```bash
python tool/readme_assets.py     # banner + mascot animation
uv run --with pillow python tool/readme_screens.py    # app screens from the landing page
```

---

## Documentation map

| File | Contents |
|---|---|
| [`CHECKPOINTS.md`](CHECKPOINTS.md) | Current position, decisions, and next steps |
| [`docs/STATUS.md`](docs/STATUS.md) | Archive up to 17 November 2026, including open issues and verification history |
| [`docs/LESSONS.md`](docs/LESSONS.md) | Failure ledger: each bug, its evidence, and the rule that prevents it |
| [`DESIGN.md`](DESIGN.md) | Design tokens and component rules (Sage and Sand, Dusk Forest) |
| [`PRD-v2.md`](PRD-v2.md) | Scope, requirements, and the 16-stage roadmap for v2 |

---

## Verification status

Claims in this README match what has been measured, not what was intended.

| Check | Result |
|---|---|
| `dart analyze` | 0 issues |
| `flutter test` | 872 tests, all green |
| CI (GitHub Actions) | passing on `main` |
| Landing gates | contrast AA light and dark, 0 horizontal overflow 320 to 1440, reduced motion honored, page under budget |
| Device run | v2.0 installed on a Galaxy A52 (Android 14); update check, profile, level-up celebration, widget taps, and the delete-task XP refund exercised by hand. The Flutter 3.50.4 build was tested on the same phone as Tazk Dev, including five widgets, reminders, and a reboot. For 2.7.0 a Tazk Dev build ran on the same phone: forms, tabs, both themes, all six widgets, and habit reminders. A reboot and a focus session with the app closed have not been tried on a phone yet. 2.7.1 has only been covered by tests so far |
| APK integrity | published SHA-256 matches the uploaded artifact |
| Security review | Strix pentest, findings closed: non-exported widget receiver, 10 MB backup import cap, download host allowlist |

Known gaps are listed in [`CHECKPOINTS.md`](CHECKPOINTS.md) rather than hidden here.

---

## Design

Tazk ships one identity in two moods.

| | Light: Sage and Sand | Dark: Dusk Forest |
|---|---|---|
| Canvas | `#F4F1EA` | `#0F1A14` |
| Surface | `#FBF9F4` | `#152219` |
| Primary | `#4A5A44` | `#8FE0A9` |
| Accent | `#D69A3C` honey | `#F2C765` honey |
| Display type | Fredoka | Fredoka |
| Body type | Plus Jakarta Sans | Plus Jakarta Sans |

Tokens, component rules, and the motion scale live in [`DESIGN.md`](DESIGN.md). The mascot is an otter with a sprout, drawn for this project.

---

## Credits

Mascot and logo are original artwork for this project. Fonts are [Fredoka](https://fonts.google.com/specimen/Fredoka) and [Plus Jakarta Sans](https://fonts.google.com/specimen/Plus+Jakarta+Sans), both under the SIL Open Font License.

<p align="center">
  <img src="docs/assets/otter-wave.gif" alt="" width="64">
</p>

<p align="center">
  <sub>Built with Flutter. Made to be used for two minutes, then closed.</sub>
</p>
