# TAU-CSC 307 Holiday Assignment — Two Flutter Apps

**Student:** Joel Olubusoro Igbekele ("Joe") · **Matric:** 24/10mss050
**Course:** TAU-CSC 307 — Mobile App Development with Flutter
**University:** Thomas Adewumi University

This repository contains my two Flutter applications for the TAU-CSC 307
holiday assignment. Each app is a complete, separately runnable Flutter
project with its own source, tests, README, visual identity and incremental
commit history.

| App | Folder | Brand | What it does |
|---|---|---|---|
| **1. Student Digital ID & Profile Card** | [`app1_student_pass/`](app1_student_pass/) | **Campus Pass** | Digital student ID with confirmed profile details, bio, academic record, copyable contact rows and a working Light/Dark switch |
| **2. Smart Unit & CGPA Calculator** | [`app2_smart_calc/`](app2_smart_calc/) | **SmartCalc** | Live temperature/length/weight converter plus a Quick CGPA Calculator with add/remove courses, validation and automatic GPA |

Both apps were designed and built from scratch for this repository. They use
one consistent visual family (ivory paper, deep emerald, warm gold; Poppins
+ DM Serif Display) while remaining clearly distinct products: Campus Pass is
an editorial digital ID with Light and Dark themes, and SmartCalc is a
two-tool study workspace in a single warm light theme.

---

## App 1 — Campus Pass (Student Digital ID & Profile Card)

![Campus Pass on a phone — Light Mode](screenshots/app1_mobile_light.png)
![Campus Pass on a phone — Dark Mode](screenshots/app1_mobile_dark.png)

* **Confirmed details only:** Joel Olubusoro Igbekele, 24/10mss050, Software
  Engineering, **300 Level** (confirmed), Thomas Adewumi University,
  TAU-CSC 307, email and phone as supplied, and the approved neutral bio.
* **GitHub is shown as `Not provided`** because no GitHub username was
  supplied; that row has no copy button, while email and phone copy to the
  clipboard with a confirmation SnackBar.
* **Working Light/Dark toggle** with a Day/Night switch in the header. The app
  starts in `ThemeMode.system` and switching overrides the device brightness;
  the palette, typography, decorative glows, cards and switch all re-theme.
* **Responsive:** single column below 920 px, two columns from 920 px, tested
  from 320×568 up to 1280×900.
* **Tests:** 42 passing (`flutter test`), `flutter analyze` clean.

Full details, design tokens and behaviour notes: [`app1_student_pass/README.md`](app1_student_pass/README.md).

## App 2 — SmartCalc (Smart Unit & CGPA Calculator)

![SmartCalc Unit Converter on a phone](screenshots/app2_converter_mobile.png)
![SmartCalc Quick CGPA Calculator on a phone](screenshots/app2_gpa_mobile.png)

* **Unit Converter:** Temperature (°C/°F/K via kelvin), Length (mm/cm/m/km/ft)
  and Weight (mg/g/kg/t/lb), converting live as you type. From/To unit pickers
  are rounded bottom sheets; Swap and Clear buttons; the result panel shows the
  value, the full equation, the formula or unit-rate reference and a rounding
  note.
* **Conversion constants from the brief:** 1 m = 3.28084 ft, 1 ft = 0.3048 m,
  1 kg = 2.20462 lb, 1 lb = 0.453592 kg, 100 cm = 1 m, plus the standard
  temperature formulas.
* **Validation:** non-numeric input, non-finite values, below absolute zero,
  negative length/weight and overflow each produce a clear message under the
  field and an error state in the result panel. Results are rounded to at most
  6 decimals with trailing zeros removed.
* **Quick CGPA Calculator:** add courses with a code/name, credit units
  (`0 < units ≤ 100`, decimals allowed) and a grade chip A–F on the Nigerian
  five-point scale (A=5, B=4, C=3, D=2, E=1, F=0). Each course tile shows its
  credit units, grade points and quality points, with a remove button and a
  Clear all action.
* **Automatic GPA:** quality points = credits × grade point; **GPA = total
  quality points ÷ total credit units**, shown to 2 decimals. Before any
  course is added the panel shows an em dash and "No GPA yet" — never a fake
  `0.00`; an all-F semester legitimately shows `0.00`. Example: CSC301 (3
  units, A) + MTH302 (2 units, B) → 23 ÷ 5 = **GPA 4.60**.
* **Scope note in the UI:** the GPA covers the courses entered on the screen
  (a quick what-if GPA), not a stored historical CGPA.
* **Responsive:** mobile brand bar + bottom `NavigationBar` below 1000 px, a
  custom side panel from 1000 px; converter splits side-by-side from 820 px
  and the CGPA page from 900 px. Tool state is kept while switching tabs via
  an `IndexedStack`.
* **Tests:** 158 passing (`flutter test`), `flutter analyze` clean.

Full details, conversion tables and validation rules: [`app2_smart_calc/README.md`](app2_smart_calc/README.md).

---

## Repository layout

```
tau-csc307-holiday-24-10mss050/
├── README.md                 # this overview
├── .gitignore                # workspace-level ignores for generated files
├── app1_student_pass/        # App 1 — Campus Pass (own Flutter project)
│   ├── lib/  test/  assets/fonts/  web/  android/  ios/
│   ├── README.md
│   └── pubspec.yaml
├── app2_smart_calc/          # App 2 — SmartCalc (own Flutter project)
│   ├── lib/  test/  assets/fonts/  web/  android/  ios/
│   ├── README.md
│   └── pubspec.yaml
└── screenshots/              # screenshots captured from the real web builds
```

## Toolchain

* Flutter 3.50.4 (stable) · Dart 3.14.4
* Dependencies per app: Flutter SDK, `material_ui: ^1.1.0`,
  `flutter_lints: ^6.0.0`. No third-party runtime packages, state-management
  libraries, network calls or image assets.
* Fonts: Poppins and DM Serif Display are bundled under the SIL Open Font
  License 1.1 in each app's `assets/fonts/` folder, with their licence files.
* Platforms generated: Android, iOS and Web. The web title, description and
  manifest, and the Android/iOS display names, are set to "Campus Pass" and
  "SmartCalc".

## How to run and test

```powershell
# App 1
cd app1_student_pass
flutter pub get
flutter run -d chrome
flutter analyze
flutter test

# App 2
cd app2_smart_calc
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
```

To build the production web bundles used for the screenshots:

```powershell
flutter build web --release
```

## Tests and verification summary

| Check | App 1 — Campus Pass | App 2 — SmartCalc |
|---|---|---|
| `flutter analyze` | No issues found | No issues found |
| `flutter test` | **42 tests passed** | **158 tests passed** |
| `dart format lib test` | formatted | formatted |

App 1 covers the profile model, palette/theme contracts and controller,
rendering of confirmed details, unconfirmed-field omission, the theme toggle
and its semantics, clipboard copy with mocked platform channel, the 919/920 px
layout breakpoint and a viewport matrix from 320×568 to 1280×900.

App 2 covers the conversion and GPA engines (all temperature pairs, exact
brief factors, validation and overflow guards, rounding and scientific
notation, the full A–F grade scale, GPA worked examples and every validation
message) plus widget tests for the converter, the CGPA page and the shell:
live conversion, unit pickers, swapping, category switching, adding/removing
courses, empty vs filled summary, live error clearing, semantics labels,
state retention across tabs, the 820/900/1000 px breakpoints and small-phone
layouts.

## Screenshots

All screenshots in [`screenshots/`](screenshots/) were captured from the real
`flutter build web --release` output rendered in Google Chrome at phone and
desktop viewports.

| File | App | Viewport | Shows |
|---|---|---|---|
| `app1_mobile_light.png` | Campus Pass | 430×932 | Light Mode, single column |
| `app1_mobile_dark.png` | Campus Pass | 430×932 | Dark Mode, single column |
| `app1_desktop_light.png` | Campus Pass | 1280×900 | Light Mode, two columns |
| `app1_desktop_dark.png` | Campus Pass | 1280×900 | Dark Mode, two columns |
| `app1_small_phone_light.png` | Campus Pass | 320×568 | Narrowest layout |
| `app2_converter_mobile.png` | SmartCalc | 430×932 | Converter: 25 °C → 77 °F |
| `app2_converter_validation.png` | SmartCalc | 430×932 | Below-absolute-zero error |
| `app2_converter_picker.png` | SmartCalc | 430×932 | From-unit bottom sheet |
| `app2_gpa_mobile.png` | SmartCalc | 430×932 | CGPA: two courses → GPA 4.60 |
| `app2_gpa_empty_mobile.png` | SmartCalc | 430×932 | CGPA empty state ("No GPA yet") |
| `app2_converter_wide.png` | SmartCalc | 1280×900 | Converter with side panel |
| `app2_gpa_wide.png` | SmartCalc | 1280×900 | CGPA with side panel |
| `app2_gpa_small_phone.png` | SmartCalc | 360×640 | Narrow phone layout |

## Git history

The repository has its own Git history with incremental commits: an
initial workspace commit, then for each app a scaffold commit, implementation
commits, a test commit and a documentation commit, followed by the root README
and screenshots. All 13 original commits are preserved unchanged, and the
repository is published publicly at
[`sunnypreye/tau-csc307-holiday-24-10mss050`](https://github.com/sunnypreye/tau-csc307-holiday-24-10mss050).

## Independence and academic integrity

* This project lives in its own folder (`tau-csc307-holiday-24-10mss050`) and
  has its own Git history, separate from the reference project
  `tau-csc307-holiday-24-10mss054`.
* The reference project was only read for comparison; it was **never
  modified**, and nothing was committed or pushed to its remote.
* Both apps here were written fresh: distinct brand names, visual identities,
  layouts, widgets, class/API names, logic implementations and tests.
