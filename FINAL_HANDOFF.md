# Graduate final handoff

## What the app does today

Graduate is a Flutter mobile-first prototype for planning semesters and estimating a credit load. It does not connect to LSU Workday and does not contain a complete, adviser-validated degree audit.

The active flow supports:

- Google sign-in scaffolding or a guest preview.
- A session-only degree timeline preference screen.
- Local semester schedule creation, editing, removal, and reopening.
- A degree-credit estimate from manually supplied total/completed/current credits, term dates, and summer preference.
- Validation that blocks completed/current credits above the entered degree total, plus an accessible save-progress/error state and retry action for a failed local write.
- A manually entered comparison of completed/in-progress and required course codes.
- A reusable Computer Engineering course map and a local import/review flow for supported XLSX and text-based PDF files.
- Course-map cards and term headers accommodate larger text; inactive prerequisite connectors have stronger contrast. The 180% text-scale widget regression passes.
- A notes-only Calendar preview; meeting times are not laid out on a weekly grid.

Google identity is not cloud sync or backend authentication. Schedules and degree-plan inputs are stored in ordinary device preferences. Guest exit and successful Google sign-out clear those planning records while preserving unrelated preference keys.

## Improvements in this audit

- Guest preview exit now clears device-local planning records and avoids exposing them to the next guest session.
- Cleanup failures keep the guest preview open, attempt to restore any planning data already removed, and provide a retry-oriented message.
- Added guest-exit regression tests for data removal, unrelated preference preservation, re-entry isolation, and cleanup failure.
- Corrected user-facing and handover statements about what is persisted and cleared.
- Updated AGP from 9.1.0 to 9.1.1 so the debug APK builds with the locally installed Flutter 3.50.0 SDK.
- Verified a synthetic XLSX and the public CSC DSA PDF through the import review screens on the Pixel 7 emulator without applying either file or disturbing its two existing schedules.
- A previous readiness pass recorded Flutter 3.47.7 checks and a 26-test PDFium-free harness. Fresh checks after the latest mark promotion are listed below and used Flutter 3.50.0 / Dart 3.14.0.

## Final visual identity and UI pass

- Added the supplied Graduate G and full wordmark assets and centralized the supplied green/teal/blue/navy palette and Material 3 styles.
- Applied consistent branding to sign-in/guest entry, My goals, Semesters, schedule detail, Course map, and Degree credit planner; updated Android launch/icon assets and iOS icon/display metadata.
- Moved the Semesters “New schedule” action into the scrolling content so it does not cover the footer. Kept the course-map pan/edit model and the single vertical ListView layout for ordinary pages.
- Made degree-planner optional course-code instructions wrap at large system text. Pixel 7 screenshots show the final screens and existing saved schedules; the captures are retained locally and excluded from the GitHub commit because they show guest-session schedule data.
- Manually integrated the three upstream UI commits from the last fetched `origin/main` (`ff12020`, `9d773ba`, `d7e0156`), including its G-cap graphic and staircase illustration, responsive sign-in, timeline preview, and clearer schedule cards. Kept the local palette and inline New schedule action. The image bytes for `assets/brand/graduate-mark.png` match upstream.
- This is an uncommitted source integration rather than a Git merge; local `main` remains four commits behind last fetched `origin/main` (`763bedc`). A fresh fetch attempt failed because Git could not start its address-resolution thread, so check for newer remote commits when network access works.
- Details and assets: [design system](DESIGN_SYSTEM.md) and [UI redesign report](UI_REDESIGN_REPORT.md).

## Run, analyze, test, and build

From the `project6graduate` directory:

```powershell
flutter pub get
flutter run
```

Project checks:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --reporter expanded
flutter build apk --debug
```

Fresh local checks used Flutter 3.50.0 / Dart 3.14.0: formatting and `flutter analyze` passed; four brand/cover/timeline tests passed in a PDFium-free harness; and `flutter build apk --debug --no-pub` completed successfully. A prior 10-test redesign suite included the 1.3 text-scale planner case. The full app test command could not reach test discovery because the Windows `pdfium_dart` native asset build needs the missing Visual Studio C++ workload. The latest recorded GitHub Actions run predates these changes. The Pixel 7 was normally rebooted, the integrated APK installed in place, and guest preview reopened. Both saved schedules remained intact, and font scale is 1.0. Synthetic XLSX and public PDF were selected and reviewed in the previous readiness pass, but not applied.

## Before calling this submission-ready

1. Decide the approved LSU data access/export method and never collect Workday passwords.
2. Obtain authoritative degree requirements/course offerings by program and catalog year; validate matching and planning with LSU advisers.
3. Replace the aggregate estimate with a requirement-aware planner for prerequisites, substitutions, repeats, transfer credit, availability, and load constraints.
4. Complete the student-data privacy/security review and select storage that meets the approved requirements before using real academic records.
5. Submit the reviewed changes and confirm the full pinned GitHub Actions workflow passes on the resulting commit, including the PDFium tests.
6. Test guest exit on a disposable emulator profile; the current emulator already held two saved schedules and was left intact.
7. Test on a real Android phone and representative iOS device if iOS is supported. Verify spoken TalkBack announcements, degree-planner text scaling, contrast across all screens, and responsive layouts.
8. Decide whether a real weekly calendar, account-based sync, and authenticated Google access are in scope; configure only approved services.
9. Replace the example Android package name, configure OAuth clients, add privacy/support materials, and complete pilot and release approvals.

## Read next

- `FINAL_READINESS_REPORT.md` — detailed findings and Nielsen heuristic review.
- `DEPENDENCY_AUDIT.md` — package versions, advisories, and update decisions.
- `TEST_RESULTS.md` — exact verification results and blockers.
- `handover.md` — architecture and repository guide.
- `docs/PROJECT_TASKS.md` — remaining product and release checklist.
