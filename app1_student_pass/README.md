# Campus Pass — Student Digital ID & Profile Card

**App 1 of the TAU-CSC 307 holiday assignment.**

| | |
|---|---|
| **Student** | Joel Olubusoro Igbekele ("Joe") |
| **Matric number** | 24/10mss050 |
| **Department** | Software Engineering |
| **Level** | 300 Level *(confirmed by the student)* |
| **University** | Thomas Adewumi University |
| **Course** | TAU-CSC 307 — Mobile App Development with Flutter |
| **Package name** | `app1_student_pass` (org `ng.edu.tau`) |
| **Brand** | **Campus Pass** — an ivory, emerald and gold "student pass" identity |

Campus Pass is a single-screen Flutter app that opens straight onto Joe's
digital student ID. The card, bio, academic record and contact details are
laid out as an editorial profile page, and a Day/Night switch in the header
re-themes the whole interface between a warm ivory Light Mode and a deep
emerald Dark Mode.

---

## Confirmed student information

Only information confirmed for this assignment is shown. Nothing is invented.

| Field | Value shown | Notes |
|---|---|---|
| Full name | Joel Olubusoro Igbekele | Preferred name "Joe" shown as *Known as Joe* |
| Matric number | 24/10mss050 | Also the initials avatar reads **JI** |
| Department | Software Engineering | Shown on the ID card and Academic Record |
| Level | 300 Level | Confirmed — the row is code-optional and disappears if unset |
| University | Thomas Adewumi University | Upper-case in the card header, title case in Academic Record |
| Course | TAU-CSC 307 — Mobile App Development with Flutter | Shown on the card and Academic Record |
| Email | joeloluwaseun51@gmail.com | Copy button + confirmation SnackBar |
| Phone | 09101512770 | Copy button + confirmation SnackBar |
| GitHub | Not provided | No username was supplied, so the placeholder is shown **without** a copy button |
| Bio | *"Software Engineering student at Thomas Adewumi University, currently taking TAU-CSC 307 — Mobile App Development with Flutter."* | Neutral bio approved by the student |

`StudentProfile` (in `lib/domain/student_profile.dart`) treats level, email,
phone and GitHub as optional:

* **Level** is omitted from both the ID card and the Academic Record when it
  is `null`, so an unconfirmed level can never leak into the UI.
* **Contact rows** with no value display `Not provided` and have no copy
  action.
* The current profile is `StudentProfile.current`, compiled into the app.

---

## What the app does

* **Editorial header** — crest mark, `CAMPUS PASS / Student Digital ID`
  wordmark, a `TAU-CSC 307` tag and the Day/Night switch. On very narrow
  phones the tag moves under the title so nothing overflows at 320 px.
* **Digital ID card** — dark emerald card with a gold hairline frame,
  ornamental arcs (`CustomPainter`), a gold-ringed initials avatar,
  institution name, full name, preferred-name line, matric plate, Department
  and confirmed Level facts, and the course block.
* **About Joe** — the approved neutral bio.
* **Academic Record** — Level, Department, Course and University rows with
  icons; Level is conditional on confirmation.
* **Contact** — Email, Phone and GitHub rows. Supplied values have a copy
  button (system clipboard via `Clipboard.setData`) followed by a SnackBar
  ("Email copied to clipboard", "Phone copied to clipboard", "GitHub copied
  to clipboard"). Unsupplied rows show `Not provided` with a neutral icon and
  no copy button.
* **Day/Night (Light/Dark) switch** — a real, working theme toggle:
  * starts in `ThemeMode.system`, following the device brightness;
  * toggling switches to an explicit `ThemeMode.light` or `ThemeMode.dark`
    and overrides the device preference;
  * the full palette, typography colours, decorative glows, section cards,
    switch track and SnackBar all change together;
  * `ThemeController` is a `ChangeNotifier` shared through a
    `ThemeScope` (`InheritedNotifier`) and can be injected in tests.
* **Responsive layout**
  * `< 920 px`: single column — ID card first, then About, Academic Record
    and Contact.
  * `≥ 920 px`: two columns — ID card on the left, the detail panels stacked
    on the right, inside a centred content cap (1120 px).
  * Verified at 320×568, 375×812, 412×915, 830–834 px tablet, 919/920 px
    breakpoint and 1280×900.
* **Accessibility**
  * The switch is exposed as a single semantics node labelled `Dark mode`
    with `toggled`, enabled and a tap action; the avatar is announced as
    *"Profile avatar with initials JI"*.
  * Copy buttons carry tooltips (`Copy email`, `Copy phone`, `Copy GitHub`).
* **No network dependency** — the avatar is typographic (initials, not an
  external image), and Poppins + DM Serif Display are bundled in
  `assets/fonts/` with their SIL Open Font License files.

---

## Visual identity

| Token | Light | Dark |
|---|---|---|
| Background gradient | `#F5F0E5 → #EFE8D9` (ivory paper) | `#082E25 → #0B3A2F` (deep emerald) |
| Card surface | `#FFFDF8` | `#0F4638` |
| Ink | `#17231F` | `#F7F1E4` |
| Accent | `#0F5B48` emerald, `#C9922E` gold | gold `#F5D79E`/`#C9922E` on emerald |

* **Typography:** Poppins (UI and labels) + DM Serif Display (names, titles,
  numerals) — bundled under the SIL Open Font License 1.1.
* **Signature elements:** the dark emerald ID card with gold hairlines and
  concentric arc ornaments, a typographic crest (`C`/`P` monogram), the
  pill-shaped Day/Night switch with sun/moon icons.
* This identity, layout, component set and code structure were designed from
  scratch for this repository and are deliberately distinct from the separate
  reference project `tau-csc307-holiday-24-10mss054` (which was not modified).

---

## Project structure

```
app1_student_pass/
├── lib/
│   ├── main.dart                     # runApp(StudentPassApp())
│   ├── app.dart                      # MaterialApp, theme wiring, ThemeScope
│   ├── domain/
│   │   └── student_profile.dart      # immutable profile model + StudentProfile.current
│   ├── design/
│   │   ├── palette.dart              # PassPalette.light / PassPalette.dark
│   │   ├── pass_theme.dart           # PassTheme.light() / PassTheme.dark()
│   │   └── theme_controller.dart     # ThemeController + ThemeScope
│   ├── screens/
│   │   └── pass_screen.dart          # responsive page shell
│   └── widgets/
│       ├── crest_mark.dart           # CP monogram
│       ├── theme_toggle.dart         # accessible Day/Night switch
│       ├── pass_header.dart          # brand header
│       ├── student_id_card.dart      # the digital ID card
│       ├── pass_section.dart         # shared section card shell
│       ├── bio_panel.dart
│       ├── academic_panel.dart
│       └── contact_panel.dart        # copy-to-clipboard rows
├── assets/fonts/                     # Poppins + DM Serif Display + OFL licences
├── test/
│   ├── helpers/pump_pass.dart        # test harness (size, brightness, controller)
│   ├── domain/student_profile_test.dart
│   ├── design/theme_test.dart
│   └── screens/pass_screen_test.dart
├── web/                              # title/description/manifest set for Campus Pass
├── android/ ios/                     # generated platform runners, app label "Campus Pass"
└── pubspec.yaml
```

Dependencies: Flutter SDK, `material_ui: ^1.1.0` (the Material wrapper package
used by this Flutter/Dart toolchain) and `flutter_lints: ^6.0.0` for analysis.
There are no third-party runtime packages.

---

## Getting started

Requires Flutter 3.50.4 / Dart 3.14.4 (the versions this project was built and
tested with).

```powershell
cd app1_student_pass
flutter pub get
flutter run -d chrome        # or: flutter run -d windows / an attached device
flutter test                 # run all tests
flutter analyze              # static analysis
flutter build web --release  # production web build
```

---

## Tests and analysis

```
flutter analyze   →  No issues found!
flutter test      →  42 tests passed
dart format       →  formatted
```

| Test file | Focus |
|---|---|
| `test/domain/student_profile_test.dart` | Confirmed profile data, initials, optional fields (`hasLevel`, `hasEmail`, …), `displayValue` placeholders, trimming, equality/immutability |
| `test/design/theme_test.dart` | Light/Dark theme construction, palette contract, custom font families, text/switch/snackbar theming, `ThemeController` mode changes and notifications |
| `test/screens/pass_screen_test.dart` | Confirmed details rendered once/twice as designed, initials avatar and its semantics, full Light → Dark → Light switch, dark-device start, semantics tap action, clipboard copy for email and phone with SnackBars, GitHub placeholder without copy, viewport matrix 320×568 / 375×812 / 412×915 / 834×1112 / 1280×900, single vs two-column at 919/920 px, unconfirmed level omission and missing-contact placeholders via an injected profile |

Widget tests run with a mocked `SystemChannels.platform` handler to capture
`Clipboard.setData` calls, so clipboard behaviour is verified without touching
the real system clipboard.

---

## Screenshots

Captured from the real release web build running in Chrome (see
`../screenshots/`):

| | |
|---|---|
| ![Light Mode on a phone](../screenshots/app1_mobile_light.png) | ![Dark Mode on a phone](../screenshots/app1_mobile_dark.png) |
| Light Mode — phone (430×932) | Dark Mode — phone (430×932) |
| ![Light Mode on desktop](../screenshots/app1_desktop_light.png) | ![Dark Mode on desktop](../screenshots/app1_desktop_dark.png) |
| Light Mode — desktop (1280×900, two columns) | Dark Mode — desktop (1280×900, two columns) |

The small-phone capture (`../screenshots/app1_small_phone_light.png`, 320×568)
shows the compact header and single-column layout at the narrowest tested
width.

---

## Behaviour notes and limitations

* **Theme persistence:** the Day/Night choice is intentionally session-only.
  The app always starts in `ThemeMode.system`; it is not saved between
  launches.
* **Static profile:** `StudentProfile.current` is the single source of the
  student's details; there is no backend, login or editing UI. This is
  deliberate — it is an ID card, not a profile editor.
* **Copy on web:** `Clipboard.setData` needs a secure context (`localhost` or
  HTTPS). On desktop and mobile the platform clipboard is used directly.
* **GitHub:** left as `Not provided` because no GitHub username was supplied;
  the row becomes clickable-copyable automatically when the field is set.
* **No image assets:** the avatar is initials by design, so the app works
  fully offline and makes no network calls.
