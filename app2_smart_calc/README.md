# SmartCalc — Smart Unit & CGPA Calculator

**App 2 of the TAU-CSC 307 holiday assignment.**

| | |
|---|---|
| **Student** | Joel Olubusoro Igbekele ("Joe") — 24/10mss050 |
| **Course** | TAU-CSC 307 — Mobile App Development with Flutter |
| **Package name** | `app2_smart_calc` (org `ng.edu.tau`) |
| **Brand** | **SmartCalc** — an ivory, emerald and gold "study desk" calculator |

SmartCalc combines two tools in one application shell:

1. **Unit Converter** — live, validated conversion for **Temperature**,
   **Length** and **Weight**.
2. **Quick CGPA Calculator** — add courses with credit units and grades on the
   Nigerian five-point scale to get an automatic GPA.

Both tools live in an `IndexedStack`, so text, unit choices, added courses and
scroll position are kept while switching between them. On phones the app uses
a compact brand bar plus a Material 3 bottom `NavigationBar`; from 1000 px
wide it switches to a custom side panel.

---

## Tool 1 — Unit Converter

### Categories and units

| Category | Units (base unit) |
|---|---|
| Temperature | °C Celsius, °F Fahrenheit, K Kelvin *(base: kelvin)* |
| Length | mm Millimetre, cm Centimetre, m Metre, km Kilometre, ft Foot *(base: metre)* |
| Weight | mg Milligram, g Gram, kg Kilogram, t Tonne, lb Pound *(base: kilogram)* |

Each category opens with a sensible default pair: °C → °F, m → ft, kg → lb.

### Conversion rules (exact constants from the brief)

* **Temperature** (via kelvin):
  * °F = (°C × 9/5) + 32, °C = (°F − 32) × 5/9
  * K = °C + 273.15, °C = K − 273.15
  * K = (°F − 32) × 5/9 + 273.15, °F = (K − 273.15) × 9/5 + 32
* **Length:** 1 m = 100 cm = 1,000 mm = 0.001 km; **1 m = 3.28084 ft** and
  **1 ft = 0.3048 m** (both directions use the stated factor).
* **Weight:** 1 kg = 1,000 g = 1,000,000 mg = 0.001 t; **1 kg = 2.20462 lb**
  and **1 lb = 0.453592 kg**.

Worked examples: 0 °C → 32 °F, 25 °C → 77 °F, −40 °C → −40 °F,
100 °C → 212 °F, 25 °C → 298.15 K, 1 m → 3.28084 ft, 100 cm → 1 m,
1 kg → 2.20462 lb, 150 lb → 68.0388 kg, 2 t → 2,000,000,000 mg.

### Live behaviour and controls

* Conversion happens **as you type** — there is no "Convert" button.
* **From / To** unit tiles open a rounded bottom sheet listing only the units
  of the active category. The current unit is ticked; the sheet can be closed
  with the close button, the barrier, or the system back gesture.
* **Swap** exchanges From and To and immediately re-converts the same value.
* **Clear** empties the field and returns the result panel to its prompt.
* Changing category resets the value field and selects that category's default
  unit pair.
* The result panel shows the converted value with unit, the full equation
  (e.g. `25 °C = 77 °F`), a formula or unit-rate reference line (e.g.
  `°F = (°C × 9/5) + 32` or `1 m = 3.28084 ft`), and a rounding note. When
  both units are identical it explains that the value is unchanged.

### Validation and number formatting

| Input | Message |
|---|---|
| empty / whitespace | prompt only — *not* an error; result panel shows "Ready when you are" |
| not a number (`abc`, `12abc`, `1,5`) | `Enter a valid number (e.g. 25 or -4.5).` |
| `NaN`, `Infinity` | `Enter a finite number.` |
| temperature below absolute zero (−273.15 °C, −459.67 °F, 0 K) | `Temperature is below absolute zero.` |
| negative length | `Length cannot be negative.` |
| negative weight | `Weight cannot be negative.` |
| result overflows a double | `That value is too large to convert. Try a smaller number.` |

* Boundary values at exactly absolute zero (e.g. −273.15 °C → −459.67 °F) are
  accepted.
* Errors appear both under the field and as a "Couldn't convert that" state in
  the result panel; no stale result is shown while the input is invalid.
* The same rules are enforced in `UnitConverter.convert`, which throws a
  `ConversionException` for invalid cross-dimension pairs, negative
  length/weight, sub-absolute-zero temperature, non-finite values and
  overflowing results.
* Output is rounded to **at most 6 decimal places** with trailing zeros and
  trailing decimal points removed (`77.0` → `77`). Very large (≥ 1e12) or very
  small (< 1e-6) magnitudes use compact scientific notation (`1e+12`).
  Negative zero is shown as `0`.

---

## Tool 2 — Quick CGPA Calculator

### Grading scale (Nigerian five-point scale)

| Grade | A | B | C | D | E | F |
|---|---|---|---|---|---|---|
| Grade points | 5 | 4 | 3 | 2 | 1 | 0 |

### Formulas

* Course quality points = credit units × grade point
* Total quality points = Σ course quality points
* Total credit units = Σ course credit units
* **GPA = total quality points ÷ total credit units** (shown to 2 decimals)

Worked example: CSC301 (3 units, A → 15 quality points) + MTH302
(2 units, B → 8 quality points) → 23 ÷ 5 = **GPA 4.60**. Every grade point
uses the same formula, so 3 units of F with no other course gives a genuine
**0.00** GPA.

### Adding, removing and clearing courses

* **Course code or name** (required, trimmed, e.g. `CSC301` or
  `Intro to Programming`), **Credit units** (required, decimal allowed,
  `0 < units ≤ 100`), **Grade** (A–F chip, required).
* **Add course** validates all three fields, adds the course, then clears the
  form for the next entry. Duplicate course codes are allowed (e.g. a retake
  or two components) and each counts separately.
* Each saved course tile shows its grade letter, code/name, credit units,
  grade, the grade point for that grade and its quality points, plus a remove
  button.

### Validation

| Field | Rule | Message |
|---|---|---|
| Course | non-blank after trimming | `Enter a course code or course name.` |
| Credit units | not empty | `Enter a credit unit.` |
| Credit units | numeric | `Enter a valid number for credit units.` |
| Credit units | finite | `Enter a finite credit unit.` |
| Credit units | not negative | `Credit units cannot be negative.` |
| Credit units | greater than zero | `Credit units must be greater than zero.` |
| Credit units | at most 100 | `Credit units cannot exceed 100.` |
| Grade | one of A–F selected | `Select a grade.` |

Before the first **Add course** tap no errors are shown. After the first
submit, each field re-validates live on every edit, so messages clear as soon
as the value becomes valid and return if it becomes invalid again. A failed
submit keeps everything the student typed. `GpaCalculator.summarize` also
throws an `ArgumentError` if handed a blank code or invalid credit units, so
an unreliable GPA can never be produced silently.

### Summary panel and empty state

* Before any course is added the result is **not** `0.00`: the ring shows an
  em dash, the copy reads "No GPA yet", and the summary explains that a first
  course is needed. Totals read 0 / 0 / 0.
* Once at least one course exists the panel shows the animated GPA ring, the
  GPA to two decimals, course count, total credit units, total quality points
  and a scope note.
* **Scope note (shown in the UI):** *"GPA for the courses entered on this
  screen — not a historical CGPA."* The tool is a quick what-if GPA
  calculator: it does not store semesters or compute a cumulative CGPA from
  past results.

---

## Responsive design and navigation

| Region | Behaviour |
|---|---|
| `< 1000 px` | Mobile brand bar (`SmartCalc`, `Unit & CGPA Calculator`, `TAU-CSC 307` tag) above the active tool; bottom `NavigationBar` with **Converter** and **CGPA** destinations |
| `≥ 1000 px` | Custom side panel (brand, `WORKSPACE` section, Converter/CGPA items with captions, "Quick tip" card) replaces the bottom bar and brand bar |
| Converter content `< 820 px` | Input card above result panel |
| Converter content `≥ 820 px` | Input card and result panel side by side (6 : 5) |
| CGPA content `< 900 px` | Form, then summary panel, then course list |
| CGPA content `≥ 900 px` | Two columns: form + course list on the left, summary on the right |

The shell and both pages were tested from **320×568** up to **1280×900** with
no overflow exceptions.

---

## Visual identity

* **Palette:** ivory paper background (`#F5F0E5` → `#EFE8D9`), soft paper
  cards (`#FFFDF8`), deep emerald (`#0F5B48` / `#07382C`), warm gold
  (`#C9922E`, `#F5D4C3`-family tints) and a coral destructive accent
  (`#C8553D`).
* **Typography:** Poppins (UI) + DM Serif Display (headlines, results, GPA
  ring), bundled in `assets/fonts/` under the SIL Open Font License.
* **Signature elements:** dark emerald result and GPA panels with gold border
  and arc ornaments (`CustomPainter`), an animated circular GPA ring, custom
  rounded unit-picker bottom sheets, grade chips that show both letter and
  grade point, and the "S" brand tile.
* SmartCalc ships in this single warm light identity; it does not include a
  dark theme (unlike App 1, which owns the Light/Dark switch requirement).
* The design, architecture, components and code are original to this
  repository and distinct from the separate reference project
  `tau-csc307-holiday-24-10mss054` (not modified).

---

## Project structure

```
app2_smart_calc/
├── lib/
│   ├── main.dart                         # runApp(SmartCalcApp())
│   ├── app.dart                          # MaterialApp with SmartTheme.light()
│   ├── design/
│   │   ├── calc_colors.dart              # CalcColors tokens + gradients
│   │   └── smart_theme.dart              # SmartTheme.light(), CalcFonts
│   ├── models/
│   │   ├── measurement.dart              # Dimension + MeasurementUnit (13 units)
│   │   ├── conversion_result.dart        # display-ready result + formula line
│   │   └── course.dart                   # Grade (A–F) + Course
│   ├── logic/
│   │   ├── unit_converter.dart           # pure conversion + validation engine
│   │   ├── gpa_calculator.dart           # pure GPA engine + GpaSummary
│   │   └── number_text.dart              # rounding / GPA / label formatting
│   ├── features/
│   │   ├── shell/calculator_shell.dart   # IndexedStack + bottom nav / side panel
│   │   ├── converter/
│   │   │   ├── converter_page.dart
│   │   │   └── widgets/                  # dimension_tabs, unit_picker,
│   │   │                                 # converter_input_card, conversion_result_panel
│   │   └── gpa/
│   │       ├── gpa_page.dart
│   │       └── widgets/                  # grade_picker, course_tile, gpa_ring,
│   │                                     # gpa_summary_panel
│   └── widgets/                          # page_heading, brand_mark, surface_card
├── assets/fonts/                         # Poppins + DM Serif Display + OFL licences
├── test/
│   ├── helpers/pump_calc.dart
│   ├── logic/                            # number_text, unit_converter, gpa_calculator
│   └── features/                         # converter_page, gpa_page, shell
├── web/                                  # title/description/manifest set for SmartCalc
├── android/ ios/                         # generated platform runners, app label "SmartCalc"
└── pubspec.yaml
```

Dependencies: Flutter SDK, `material_ui: ^1.1.0` and `flutter_lints: ^6.0.0`.
No third-party runtime packages, state-management libraries or network calls.

---

## Getting started

Requires Flutter 3.50.4 / Dart 3.14.4.

```powershell
cd app2_smart_calc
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
flutter test      →  158 tests passed
dart format       →  formatted
```

| Test file | Focus |
|---|---|
| `test/logic/number_text_test.dart` | Trimming zeros, 6-decimal rounding, scientific notation, negative zero, GPA 2-decimal format, singular/plural labels, invalid arguments |
| `test/logic/unit_converter_test.dart` | Dimension/unit catalogue (13 units), validation messages, every temperature pair, metric prefixes, exact brief factors for m↔ft and kg↔lb, identity conversions, cross-dimension errors, negative/absolute-zero guards, overflow guard, round trips, `ConversionResult` equation/ratio/formula lines |
| `test/logic/gpa_calculator_test.dart` | Grade scale and parsing, quality points, all validation messages (code, credit, grade), `isCourseValid`, empty summary, single/multi-course GPA calculations, all-F 0.00 GPA, decimal credits, duplicates, order independence, full semester, invalid input rejection |
| `test/features/converter_page_test.dart` | Opening state, live conversion as text changes, negative/decimal input, validation states and recovery, Clear, unit pickers for all categories, closing the sheet, Swap, category switching, 820 px layout breakpoint and 320×568 small-phone flow |
| `test/features/gpa_page_test.dart` | Empty state (no fake 0.00), adding courses, 4.60 worked example, whole A–F scale, all-F 0.00, decimal credits, 100-credit boundary, duplicates, removing first/middle/last, Clear all, all validation rules and live error clearing, semantics labels, state retention across navigation, 900 px breakpoint and viewport matrix 320×568 → 834×1112 |
| `test/features/shell_test.dart` | Bottom navigation vs side panel at the 1000 px breakpoint, destination labels/tooltips, `IndexedStack` index changes, state retention in both directions (including units/swap and half-filled forms), SmartCalc theme identity, small-screen rendering 320×568 / 360×640 / 390×844 |

---

## Screenshots

Captured from the real `flutter build web --release` output running in Chrome
(see [`../screenshots/`](../screenshots/)). Phone captures use a 2× device
pixel ratio (860×1864 PNG for a 430×932 viewport; 720×1280 for the 360×640
small phone); desktop captures are 1280×900 at 1×.

| Screenshot | Viewport | Shows |
|---|---|---|
| [`app2_converter_mobile.png`](../screenshots/app2_converter_mobile.png) | 430×932 | Unit Converter: 25 °C → 77 °F, live result with the equation and formula |
| [`app2_converter_validation.png`](../screenshots/app2_converter_validation.png) | 430×932 | `-300` °C rejected: inline error and the "Couldn't convert that" result state |
| [`app2_converter_picker.png`](../screenshots/app2_converter_picker.png) | 430×932 | "Convert from" unit picker bottom sheet (Celsius, Fahrenheit, Kelvin) |
| [`app2_gpa_mobile.png`](../screenshots/app2_gpa_mobile.png) | 430×932 | Quick CGPA Calculator scrolled to the result: CSC301 (3 units, A) + MTH302 (2 units, B) → **GPA 4.60**, 2 courses / 5 credit units / 23 quality points, with both course tiles |
| [`app2_gpa_empty_mobile.png`](../screenshots/app2_gpa_empty_mobile.png) | 430×932 | Empty state before any course: em-dash ring, "No GPA yet", 0 / 0 / 0 |
| [`app2_converter_wide.png`](../screenshots/app2_converter_wide.png) | 1280×900 | Desktop side panel with the converter input card and result panel side by side |
| [`app2_gpa_wide.png`](../screenshots/app2_gpa_wide.png) | 1280×900 | Desktop side panel with the form and course tiles on the left and the GPA summary (4.60) on the right |
| [`app2_gpa_small_phone.png`](../screenshots/app2_gpa_small_phone.png) | 360×640 | Small phone: GPA summary and "Your courses" after adding two courses |

---

## Behaviour notes and limitations

* **No persistence:** courses and the last entered value live in memory for
  the session (kept while switching tools). Closing the app resets them.
* **GPA, not CGPA:** the panel calculates the GPA of the courses currently
  entered; it does not keep previous semesters, so it is not a cumulative
  record. The UI states this explicitly.
* **Feet/pounds factors:** the converter uses the exact constants from the
  brief (1 m = 3.28084 ft, 1 ft = 0.3048 m, 1 kg = 2.20462 lb,
  1 lb = 0.453592 kg). Because these rounded constants are not exact
  reciprocals, a m → ft → m or kg → lb → kg round trip can differ by roughly
  one part in a million (e.g. 70 kg → 154.3234 lb → 69.99986 kg).
* **Single light theme:** SmartCalc deliberately has no dark mode; the Day/
  Night toggle requirement belongs to App 1 (Campus Pass).
* **Keyboard:** numeric keyboards are requested on mobile
  (`TextInputType.numberWithOptions(decimal: true, signed: true)`), but text
  input is still validated manually so web/desktop keyboards behave
  identically.
