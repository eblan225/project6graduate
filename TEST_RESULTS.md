# Test and verification results

**Date:** 4 December 2026<br>
**Branch:** `main`<br>
**CI SDK:** Flutter 3.47.7 (workflow pin)<br>
**Fresh local SDK:** Flutter 3.50.0 / Dart 3.14.0<br>
**Hosted Actions:** the recorded run below predates the integrated changes and does not verify them.

## Automated checks

| Check | Result | Evidence / limits |
| --- | --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | **PASS** | Final check: 49 Dart files, 0 changes needed. |
| `flutter analyze --no-pub` | **PASS** | Fresh Flutter 3.50.0 / Dart 3.14.0 run: `No issues found!` |
| `flutter test --no-pub test/brand_system_test.dart` in repository | **BLOCKED before test discovery** | `pdfium_dart`'s Windows native build hook requires Visual Studio component `Microsoft.VisualStudio.Component.VC.Tools.x86.x64`, which is not installed. No project assertions ran in the app package. |
| Final isolated regression suite | **PASS: 4 tests** | Three brand/asset/degree-cover phone-layout tests plus a timeline test passed in the PDFium-free harness. The timeline test checks that entering a start year updates the estimated final term. It does not verify the full app dependency graph. |
| Earlier redesign regression suite | **PASS: 10 tests (before GitHub mark promotion)** | Branding tokens/assets, course-map editing/large-text behavior, and degree-planner inputs/validation (including 1.3 text scale) passed in a temporary harness that omits PDFium. |
| Earlier isolated regression suite | **PASS: 26 tests (previous readiness pass)** | Auth/guest cleanup, degree planner, course map, course-plan model, flowchart layout, and schedule detail passed in a temporary package that omits PDFium. This earlier count predates the final visual pass. |
| Isolated sample parser probes | **PASS: 2 probes** | A synthetic XLSX containing a course/credits plus grade/status was parsed with grades/status excluded; a short synthetic PDF-text string produced unknown credits for manual review. These probes do not replace end-to-end import testing. |
| `flutter build apk --debug --no-pub` | **PASS** | Fresh Flutter 3.50.0 / Dart 3.14.0 build after the GitHub mark change. APK at `build/app/outputs/flutter-apk/app-debug.apk`. Gradle emitted upcoming support-window warnings for Gradle 9.3.1, AGP 9.1.1, and Kotlin 2.4.10, but completed successfully. |

## GitHub Actions

The workflow at `.github/workflows/flutter-ci.yml` pins Flutter `3.47.7`. The latest recorded run is [run 47189112131](https://github.com/eblan225/project6graduate/actions/runs/47189112131), successful on commit `3e5277d8f21384de259694e40075b32b01fdead1` on 3 December 2026. It predates the fetched GitHub updates and all current uncommitted work, so it does not verify this checkout. The last successfully fetched `origin/main` ref is `763bedc`, four commits ahead of local `HEAD`. Those upstream UI changes have been manually integrated into the current working tree, including all nine upstream-changed paths; the branch itself has not been merged or committed. A new fetch attempt during this review failed because Git could not start its address-resolution thread, so newer remote commits cannot be ruled out.

## Manual app checks

- ADB was restarted and the confirmed Pixel 7 AVD (`Pixel_7`) completed a normal Android reboot. The integrated APK was installed in place with `adb install -r --no-streaming`; no cold boot or data wipe was needed.
- Entered guest preview after installation. The Semesters screen showed both pre-existing schedules; guest preview remains active and no saved schedule data was deleted.
- Visually inspected the integrated sign-in cover and guest action, the live My goals timeline, Semesters with the saved count and updated cards, Course map, and Degree credit planner. Scrolling was checked on My goals, Semesters, and the planner; the course map panned horizontally. No schedule values were edited.
- Entered `2026` in the session-only My goals start-year field to confirm the preview changed to Spring 2030; did not press Continue, so no goals were saved. Emulator text scale is 1.0.
- Android font scale was temporarily set to 1.3 for review; the two course-code helper messages visibly wrap and the pages remain vertically scrollable. It was restored to 1.0 after capture.
- Local Pixel 7 screenshots show the GitHub G-cap and staircase sign-in hero, successful guest entry, live timeline, saved schedules, the panned course map, and the scrolled degree planner. They remain in the local checkout and are excluded from the GitHub commit because some show guest-session schedule data.
- Selected a generated synthetic XLSX through the app picker. Its review screen showed the synthetic course and 3 credits, and stated that grade/status data are ignored. The import was not applied.
- Selected the repository's public CSC DSA PDF through the app picker. The review screen recognized 40 course/elective boxes and showed ambiguous connector candidates for manual review. The import was not applied.
- Android accessibility hierarchy exposed descriptive names for guest controls, course-map actions/cards, and degree-planner fields. This verifies exposed semantics, not spoken TalkBack output.
- Checked key foreground colors against their backgrounds: primary purple 4.86:1, muted text 4.74:1, error text 6.54:1, and notice text 7.60:1. Inactive course-map connectors were changed from `#B9B1CB` to `#8A829C`, increasing contrast from 2.06:1 to 3.65:1 on white and from 1.79:1 to 3.18:1 on the alternate lane.
- Added and passed a course-map widget test at 180% text scaling. Course-map cards and term headers now reserve more height as text grows. The final emulator review also checked the enlarged-text degree planner. Spoken TalkBack and a complete contrast/WCAG audit remain unverified.
- Google sign-in was not attempted: this checkout has no Google client IDs or `android/app/google-services.json`. Authentication was not faked.

## Scope and remaining verification

The full project test command needs a Windows Visual Studio C++ workload to build `pdfium_dart`, or it can run on a supported CI host. The fresh Android build and analyzer passed locally on Flutter 3.50.0 / Dart 3.14.0. The workflow is pinned to 3.47.7. The recorded GitHub Actions result predates the fetched `origin/main` update and integrated changes; no fresh hosted run for this tree is recorded here.

Import validation used a synthetic XLSX and the public PDF fixture, both in review-only mode, in the previous targeted readiness pass. Applying imports to schedules, testing additional malformed/oversized files, validating other PDF layouts, actual Google OAuth, spoken TalkBack announcements, and a full physical-device accessibility audit remain future checks. The current worktree is uncommitted; the hosted Actions run is for the prior committed revision.
