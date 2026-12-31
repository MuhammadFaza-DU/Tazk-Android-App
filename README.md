<p align="center">
  <img src="docs/assets/tazk-banner.png" alt="Tazk and its sprout-wearing otter" width="820">
</p>

<p align="center">
  <img src="docs/assets/otter-wave.gif" alt="Tazk mascot waving" width="104">
</p>

<h3 align="center">Plan your day and track your spending offline.</h3>

<p align="center">
  Check off tasks, build habits, run a focus timer, and log income and expenses in rupiah.<br>
  Your records stay on your Android phone. No account or ads.
</p>

<p align="center">
  <a href="https://tazk-manager-mfdu.vercel.app/en/"><img alt="Download APK" src="https://img.shields.io/badge/Download-APK-4A5A44?style=flat-square&logo=android&logoColor=white"></a>
  <a href="https://github.com/MuhammadFaza-DU/Tazk-Android-App/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/MuhammadFaza-DU/Tazk-Android-App/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Version" src="https://img.shields.io/badge/version-2.8.2-4A5A44?style=flat-square">
  <img alt="Min SDK" src="https://img.shields.io/badge/Android-10%2B-4A5A44?style=flat-square&logo=android&logoColor=white">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white">
  <img alt="License" src="https://img.shields.io/badge/License-MIT-C97B5A?style=flat-square">
</p>

<p align="center">
  <a href="https://tazk-manager-mfdu.vercel.app/en/">Download the APK</a> ·
  <a href="https://tazk-manager-mfdu.vercel.app/en/privacy/">Privacy</a> ·
  <a href="DESIGN.md">Design system</a>
</p>

---

## Screenshots

<p align="center">
  <img src="landing/public/img/layar/en/home-terang-282.webp" alt="Home: level and XP, today's tasks and habits, and the focus timer" width="156">
  <img src="landing/public/img/layar/en/habits-terang-282.webp" alt="Habits: the week, progress for the day, and a list to check off" width="156">
  <img src="landing/public/img/layar/en/fokus-terang-282.webp" alt="Pomodoro: focus timer linked to a habit" width="156">
  <img src="landing/public/img/layar/en/uang-terang-282.webp" alt="Money: what is left, income, expenses, and entries by day" width="156">
  <img src="landing/public/img/layar/en/statistik-terang-282.webp" alt="Statistics: completion rate, focus time, XP, and habit heatmap" width="156">
</p>

<p align="center">
  <sub>Version 2.8.2 with sample data. Light theme, English.</sub>
</p>

---

## What it does

**Home** shows your level, XP, and streak above today’s tasks and habits.
The focus card below them shows your chosen duration or the time left in
your current Pomodoro session, even when paused. Tap the button to return
to that session. You can link a session to a habit like reading and review
your focus time in **Statistics**. After lunch, use the Money widget to log
the cost of your meal without opening the full app.

| Area | What you get |
|---|---|
| **Tasks** | Grouped into late, today, tomorrow, and later, with their own search. Priority (high 15 / medium 10 / low 5 XP), date, time, location, subtasks you can drag into order and that can auto-complete the parent. Swipe right to complete, left to delete with Undo |
| **Habits** | Daily, chosen weekdays, every few days, or monthly, with a start date. A day view and a list of all habits grouped by schedule. Remove one day or everything from that day on |
| **Pomodoro** | 15/25/45/60 minute presets, editable durations (1 to 180 minutes), optional habit link. A session is recorded even when the app is closed |
| **Calendar** | Tasks and habits in one view, with a per-day detail panel |
| **Money** | Track income, expenses, and your balance in whole rupiah. Create categories, search all transactions, or compare spending with a monthly recap and a six-month chart. Tazk keeps one ledger. |
| **Statistics** | Completion rate, focus minutes, XP per period, a 13×7 habit heatmap, and one insight line. A metric with no data shows a dash, never a fake zero |
| **Gamification** | XP, levels, streaks, freezes, badges, and cosmetic unlocks. Undo the last task or habit you completed today and your streak returns to yesterday’s count. Your personal best and badges stay unlocked. |
| **Reminders** | Tasks, habits, streak warnings, and finished focus sessions |
| **Widgets** | Five home screen variants with scrollable lists, plus a quick-add button for money. All follow the app theme |
| **Backup** | JSON export and import up to 10 MiB, SHA-256 checksum, a preview before restoring, and a reminder after 30 days |
| **Languages** | Indonesian and English, chosen during onboarding |
| **Update check** | Manual, from Settings. No background polling |

---

## Install

The app is distributed as a signed APK, not through the Play Store.

| APK details | Production build |
|---|---|
| Package | `com.tazk.tazk` |
| Version | `2.8.2` (2082) |
| Min SDK | `29` (Android 10) |
| Target SDK | `36` |
| Size | 59.3 MB (59,245,386 bytes, ARM and ARM64 in one APK) |
| SHA-256 | `48f2953af0bf024e7fafc53196471011297acda9ceeb64155f794ceaf8a8bd1e` |
| Signing | release keystore, per-ABI split builds also available |

> **Upgrading from 2.0.1?** Export a backup from Settings and keep
> it somewhere safe **before uninstalling**. Uninstalling deletes your local
> data. That version used a different signing key, so you need to remove
> the old app, install the new APK, and restore your backup.
> [Follow the migration guide](https://tazk-manager-mfdu.vercel.app/en/#pindah).

1. [Download the APK](https://tazk-manager-mfdu.vercel.app/en/) and compare its SHA-256 checksum with the one on the download page.
2. Open the APK on your phone. If Android asks, allow your browser or file manager to install it.
3. On version 2.5.1 or later, install the update over your existing app. Tazk Dev installs separately.

---

## Privacy

Tazk stores tasks, habits, focus sessions, and financial records in SQLite on your phone.

| Permission | Why |
|---|---|
| Notifications | Reminders for tasks, habits, streaks, focus sessions |
| Exact alarm | Fire reminders on time instead of within a window |
| Boot completed | Re-arm reminders after a reboot |
| Battery optimisation exemption | Optional. Only affects whether widget taps are deferred while the app is idle |

There are no accounts, ads, analytics, or telemetry. Tazk does not request
camera, microphone, location, or storage permissions.

If you open a task location in Maps, the map service receives the text you
entered. A JSON backup can contain that text, personal details, and financial
records. Anyone with the file can read it. Check that the receiving app saved
your backup before removing Tazk or switching phones.

**Checking for updates** is optional. When you tap the update check in
Settings, Tazk requests `version.json` from its download site. It does not
upload your records or check for updates in the background.
[Read the privacy policy](https://tazk-manager-mfdu.vercel.app/en/privacy/).

---

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter 3.50.4 / Dart 3.14.4 |
| State | Riverpod 2.6 |
| Storage | Drift + SQLite, schema v13, every migration covered by a test |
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
docs/             design references, plans, artifacts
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

To refresh the README artwork after changing the source images:

```bash
python tool/readme_assets.py     # banner + mascot animation
```

The screenshots above use the English WebP files in `landing/public/img/layar/en/`.

---

## Documentation map

| File | Contents |
|---|---|
| [`DESIGN.md`](DESIGN.md) | Design tokens and component rules (Sage and Sand, Dusk Forest) |
| [`PRD-v2.md`](PRD-v2.md) | Scope, requirements, and the 16-stage roadmap for v2 |

---

## Verification status

These results describe the documented release checks. Device coverage varies by version.

| Check | Result |
|---|---|
| `dart analyze` | 0 issues |
| `flutter test` | 1,043 tests passed |
| CI (GitHub Actions) | passing on `main` |
| Landing gates | contrast AA light and dark, 0 horizontal overflow 320 to 1440, reduced motion honored, page under budget |
| 2.8.2 | Tests cover undoing the last completion, mixed tasks and habits, freezes, reminder scheduling, migration from schema v12, and backup restore. Tasks checked before the upgrade have no recorded completion time. Installing over 2.8.1, widget updates, and alarm delivery still need physical device checks. |
| 2.8.1 | Home tests cover timer updates, pause, navigation, both themes and languages, and 200% text at 320 dp. |
| 2.7.0 (Tazk Dev) | Forms, tabs, both themes, all six widgets, and habit reminders on a Galaxy A52 running Android 14. Reboot behavior and a focus session with the app closed still need device checks for this build. |
| Earlier device checks | On the same phone, v2.0 covered manual updates, profile, level-ups, widget taps, and the XP refund after deleting a task. A later Flutter 3.50.4 development build covered five widgets, reminders, and a reboot. |
| APK integrity | published SHA-256 matches the uploaded artifact |
| Earlier security review | Non-exported widget receiver, backup import size cap, and download host allowlist |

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
