# Project 6 handover

Updated 4 December 2026. This handover distinguishes the current schedule prototype from the intended LSU degree-planning product and records the final targeted demonstration review.

## Product goal

The intended app is a phone-first LSU degree planner. Students should be able to provide course history and program/catalog information, identify remaining requirements, and estimate semester loads for a target graduation date. Workday access and authoritative LSU curriculum data are not yet available or implemented. Never collect Workday passwords or present a prototype plan as an official degree audit.

## Current app functionality

The active app flow is titled **Graduate!** and supports manual semester schedules:

- Create a semester schedule with a name and one or more class entries.
- Optionally enter plain-text meeting-time notes after `|` when creating the schedule.
- Add or edit individual classes and their meeting-time notes.
- Remove a class or delete a semester after confirmation.
- Open a Calendar preview; it lists entered class notes but does not parse times or draw a real weekly calendar.
- Save schedules locally and restore them on app launch. No account or cloud sync is used.
- Open the Degree credit planner from the school icon on the schedule list.
- Enter the total credit requirement from an official audit, completed credits, current-term credits, current term, graduation target, and whether summer terms are part of the plan.
- Optionally enter completed/in-progress course codes and required course codes from an audit; the planner compares normalized codes and lists requirements not found in the completed/in-progress list.
- Calculate the credits remaining after the current term and an even future-term load through the selected graduation term. Plan inputs are saved locally.
- Import XLSX or PDF course data into a review step before applying it. Synthetic XLSX and the public CSC DSA flowchart PDF were opened to their review screens on the Pixel 7 emulator; neither was applied, and the two existing schedules were left intact.
- Course-map connector lines use a stronger inactive contrast color. Course cards and term headers expand with larger text; an 180% text-scale widget regression test passes.

`ScheduleRepository` and `DegreePlanRepository` separate app screens from storage. Their preferences implementations store JSON using Flutter shared preferences. `ScheduleClass`, `SemesterSchedule`, and `DegreePlanInput` define local records and JSON mapping. `DegreePlanner` is a pure calculation module for the future-term credit estimate. `TigerTrackApp` accepts a schedule repository override for testability.

The older `lib/models/academic_models.dart`, `lib/data/`, and `lib/screens/` files are scaffolding for course-level degree planning and are not part of the active Graduate! navigation flow. The current planner can compare manually supplied course-code lists, but it does not import Workday data or verify that the manually supplied requirements are complete or correct for a student's program/catalog year. Its credit estimate uses aggregate totals and does not account for prerequisites, course availability, credit caps, or LSU policies.

The app now starts with a Google sign-in or guest-preview gate. Google OAuth platform setup is documented in `docs/GOOGLE_SIGN_IN.md`; sign-in is not configured until those platform credentials are supplied, and it does not provide cloud sync. Degree timeline preferences are kept in the active session. Ending a guest preview or signing out clears the local semester schedules and degree-plan inputs; unrelated device preferences are preserved. If cleanup fails, the current session stays open so the user can retry.

Google OAuth was not tested: no OAuth client IDs or `android/app/google-services.json` are configured in this checkout. Android's accessibility hierarchy exposed descriptive control names and labels, and the main course-map large-text layout was tested at 180%. The final redesign pass also checked the degree planner with enlarged system text and its course-code helper messages now wrap. Spoken TalkBack output and a full WCAG audit remain unverified. The inactive course-map dependency connector color was raised to improve contrast; other screens still need a complete contrast and accessibility audit.

## Visual design and final verification

The current active screens use the provided Graduate G and wordmark assets, the upstream staircase cover illustration, and a shared green/teal/blue/navy Material 3 system. My goals includes a live semester timeline preview. Semesters uses a clear title, saved count, and compact schedule cards; its New schedule control stays inline so it does not cover the footer. Pixel 7 screenshots are retained locally under `screenshots/ui-redesign/` and excluded from GitHub because some show saved guest schedules; see `DESIGN_SYSTEM.md` and `UI_REDESIGN_REPORT.md` for details.

Fresh local checks used Flutter 3.50.0 / Dart 3.14.0: format (49 files), analysis, Android debug build, and four focused brand/timeline tests passed. A prior 10-test isolated redesign suite included the 1.3 text-scale planner case. Full app tests remain blocked before test discovery by the missing Visual Studio C++ component required by the Windows PDFium hook. The Pixel 7 was rebooted normally and the integrated APK installed in place; its existing schedules remain, guest preview is active, and font scale is 1.0. No hosted Actions run for the integrated changes is recorded yet.

## Persistence and data limits

Local preferences are convenient for this prototype, but schedules and degree inputs can reveal personal information. Shared preferences are not encrypted storage, cloud backup, or a durable database guarantee. Do not store passwords or secrets there. If saved JSON cannot be decoded, the app shows an error state and leaves the stored value untouched instead of replacing it with empty data.

## Repository guide

- `lib/main.dart`: app entry, welcome route, and repository injection.
- `lib/auth/`: Google identity adapter, sign-in UI, and guest-preview gate.
- `lib/models/degree_timeline.dart`: Fall/Spring timeline used by welcome preferences and semester name templates.
- `lib/schedules/`: schedule model, repository, list, creation, and detail flows.
- `lib/degree_planning/`: configurable degree-credit inputs, academic term handling, estimator, and persistence.
- `lib/ui/app_theme.dart`: shared theme and page widgets.
- `test/widget_test.dart`: schedule create/edit and reload behavior using an in-memory test repository.
- `test/degree_plan_test.dart`: future-term credit distribution, summer inclusion, target-term validation, and course-code matching.
- `test/degree_plan_screen_test.dart`: saved estimate display and update behavior.
- `docs/PROJECT_TASKS.md`: overall LSU product implementation and release checklist.
- `.github/workflows/flutter-ci.yml`: format, analyze, test, and Android debug build job.

## Local setup

From the `project6graduate` directory:

```powershell
flutter pub get
flutter run
```

Checks used by CI:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

## Semester class-count fix

Commit `b63126a1ad80fb0a1d92779e9c3b2f8021ee74fd` refreshes the semester's class count when returning to the list after adding or removing a class. The refresh checks that the widget is still mounted and preserves the existing save behavior.

Manual verification steps (not run):

1. Open an existing semester schedule and note its class count.
2. Add a class, return to the semester list, and confirm that its class count increases immediately.
3. Reopen the semester, remove a class and confirm removal, then return to the list and confirm that its class count decreases immediately.

ECC confirmed the fix by source inspection and `git diff --check` passed. Flutter tests and emulator checks were not run.

## Remaining work

1. Confirm LSU-approved Workday/API/export access and supported degree requirement sources.
2. Define the student, course-history, catalog, requirement, and course-offering models.
3. Import completed/in-progress courses and authoritative requirements, then replace the simple code-list comparison with validated requirement-slot matching.
4. Expand the estimator to honor specific remaining courses, prerequisites, availability, and approved load constraints.
5. Add secure account/data handling only after LSU privacy and access requirements are known.
6. Replace the placeholder Calendar preview with structured meeting-day/time support if a real weekly calendar remains in scope.

No live Workday connection, LSU rule verification, course conflict detection, or official audit capability is present.
