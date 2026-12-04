# Graduate final readiness report

**Audit date:** 4 December 2026<br>
**Branch / baseline:** local `main` at `3e5277d8f21384de259694e40075b32b01fdead1`; last fetched `origin/main` at `763bedc` (four commits ahead)<br>
**Stack:** Flutter/Dart mobile-first app; local SharedPreferences storage; Google sign-in identity scaffold; no backend, database, or Workday integration.

## Overall assessment

Graduate is a useful phone-first prototype and can produce an Android debug APK. It is not yet a finished LSU degree-planning product and should not be presented as an official audit or graduation guarantee. Its strongest working paths are manual semester schedule editing, a configurable aggregate credit estimate, a manually reviewed course-map prototype, and local XLSX/text-PDF import. Those paths remain dependent on student-entered data and have not been validated against LSU policy.

The most important product-readiness gap is still institutional data access and correctness: there is no Workday connection, approved data source, verified catalog, or adviser-validated rule set. This cannot be safely filled in without LSU-approved access and authoritative requirements. A second important issue found in this audit was that leaving a guest preview retained device-global schedule and degree-plan records. The guest exit path now clears those records, preserves unrelated preferences, and keeps the guest view open if cleanup fails. Regression tests were added, but this Windows environment cannot start Flutter tests because its `pdfium_dart` native asset hook requires a missing Visual Studio C++ workload.

## Findings by severity

### Critical

None identified in the inspected prototype. This is a code review, not a formal penetration test or LSU privacy approval.

### High — product readiness

1. **No Workday integration or authoritative LSU requirements.** The app accepts student-entered credits/course codes and a bundled Computer Engineering 2026–27 chart; it does not fetch or validate a student's Workday record, program, catalog year, substitutions, or official audit. Impact: it cannot establish which classes a particular student still needs or guarantee on-time graduation. The Workday access decision, permitted export/API, requirement source, and adviser validation remain release blockers. See `README.md`, `docs/COURSE_MAP.md`, and `docs/PROJECT_TASKS.md`.
2. **Student planning data is stored in ordinary device preferences.** The code stores schedules and degree-plan inputs as JSON in `SharedPreferencesAsync`; this is convenient prototype storage, not encrypted storage or a durable database. Do not use it for secrets or real student records until LSU privacy/security requirements, retention/deletion, and an appropriate storage design are approved. See `lib/schedules/schedule_repository.dart` and `lib/degree_planning/degree_plan_repository.dart`.
3. **The full project regression suite is still blocked on this Windows host.** The normal Flutter test command fails before test discovery because the `pdfium_dart` native asset hook requires Visual Studio component `Microsoft.VisualStudio.Component.VC.Tools.x86.x64`. In the final visual pass, 9 branding, degree-planner, and course-map widget tests passed in a temporary package without PDFium. A previous readiness pass recorded 26 isolated auth, degree-planning, schedule, course-map, and flowchart tests. These isolated runs do not verify the full dependency graph or PDFium runtime.

### Medium — functionality and reliability

1. **Guest exit retained previous guest data (fixed in this change).** `AuthGate` previously switched to sign-in without clearing schedule and degree-plan repositories, which use device-wide preference keys. A later guest could load the earlier guest's records. Guest exit now clears only the two planning repositories. Cleanup snapshots existing records and attempts to restore them if either removal fails; it does not leave the guest view on failure. Regression coverage was added in `test/auth_sign_out_test.dart`; runtime test execution remains blocked as noted above.
2. **The estimate is intentionally aggregate and incomplete.** `DegreePlanner` distributes remaining total credits across future terms, and course matching compares normalized code strings. It does not model prerequisites, repeats, transfer equivalencies, minimum grades beyond the sample map, course availability, credit caps, substitutions, or program/catalog rules. The app tells users to use an official audit; keep that warning visible.
3. **Calendar is not a real calendar.** Meeting notes are unstructured text and the Calendar tab displays a preview/list rather than a weekly grid or conflict check. The app currently labels this limitation.
4. **Several data scopes have different lifetimes.** Course-map edits and degree-timeline goals are session-only; schedules and degree-plan inputs persist locally and are cleared on sign-out/guest exit. The UI and documentation now describe these distinctions more clearly, but a saved account profile and cross-device sync do not exist.
5. **Google sign-in is not production-configured.** Client IDs/platform registration are required, and Google identity does not authenticate a backend or provide cloud sync. Real OAuth flows were not verified.
6. **Accessibility and device coverage remain partial.** The Pixel 7 accessibility hierarchy exposed descriptive names for key controls. Foreground contrast was measured for selected theme colors, and the course-map inactive connector color was raised above 3:1 against both lane backgrounds. Course-map large-text layout passes at 180% text scaling. The final redesign pass also checked enlarged system text on the degree planner and fixed its optional course-code helper text to wrap; emulator screenshots show the wrapped result. Spoken TalkBack announcements, a full WCAG/contrast audit, and physical-device testing remain unfinished.

### Low — maintenance and polish

1. `lib/data/`, `lib/screens/`, and older academic model files are scaffolding outside the active `TigerTrackApp` navigation. Keep their status clear to avoid extending the wrong flow; no speculative deletion was made.
2. The Android build uses AGP 9.1.1. The fresh final local build passed on Flutter 3.50.0 / Dart 3.14.0. The workflow remains pinned to Flutter 3.47.7; the latest hosted success predates this working tree. Gradle reported upcoming support-window warnings for the current wrapper/plugin versions, but the build succeeded.
3. Dependency updates are available, but no pub packages were upgraded in this change. See `DEPENDENCY_AUDIT.md`.
4. `analysis_options.yaml` includes `flutter_lints` but does not enable Dart's stricter inference/cast/raw-type checks. Consider enabling stricter checks incrementally so existing warnings can be handled without turning on broad new enforcement during this stabilization pass.

## ECC instruction files applied

- `ecc:dart-flutter-patterns`: kept async cleanup explicit, used lifecycle-safe state updates after awaiting cleanup, and avoided swallowing Dart `Error` types as routine storage exceptions.
- `ecc:flutter-dart-code-review`: reviewed repository/widget boundaries, state lifecycle, loading/error paths, validation, dependency constraints, and testability; added an injectable auth dependency for lifecycle tests and reran analysis.
- `ecc:security-review`: traced local student-planning data and sign-out cleanup, confirmed cleanup is limited to the two planning repositories, checked preservation/rollback behavior, inspected local import size constraints, and verified that no secrets or Workday credentials are added.
- `ecc:accessibility`: reviewed native form/navigation semantics, icon tooltips, touch sizing, scrolling, and error communication. This was a source-level pass; it is not a completed WCAG conformance or assistive-technology test.

These ECC skill files provide review instructions and checklists. They are distinct from ordinary code edits and local tool runs; no ECC agent execution or formal security/accessibility certification is claimed.

## Security and data-handling review

- No backend/API exists, and the app does not request Workday credentials. Google sign-in asks for basic identity only; its configuration is not supplied in this repository.
- The XLSX picker limits selected files to 10 MB, PDF processing is limited to 30 pages, and spreadsheet declared uncompressed size is checked against 20 MB before worksheet XML is read. Parsing happens locally; imports are not uploaded or persisted automatically.
- Planning data is stored in ordinary SharedPreferences, not encrypted. Do not input sensitive identifiers or passwords. No production secret or service credential was added.
- Sign-out and guest exit remove only the schedule and degree-plan repository keys; unrelated preference keys are preserved. If cleanup fails, the app keeps the current session open and shows a retry-oriented error.
- A full automated Pub advisory scan was unavailable (`flutter pub audit` is not a supported command in the installed SDK). Public Flutter package advisories checked for the resolved Android plugin versions are documented in `DEPENDENCY_AUDIT.md`.

## Nielsen usability review

| Heuristic | Current assessment |
| --- | --- |
| 1. Visibility of system status | Loading indicators, import progress, and storage errors are present. Planner saving now shows a busy indicator and retains the unsaved estimate with a retry action after storage failure. |
| 2. Match between system and real world | LSU terms and semester labels are used. The app clearly disclaims Workday access and official-audit status. |
| 3. User control and freedom | Cancel and confirmation flows exist for destructive edits. Guest exit now clears its local planning records and offers a failure path that leaves the preview open. |
| 4. Consistency and standards | The active app uses shared theme tokens and standard Material form/navigation controls. Older inactive scaffolding is less aligned. |
| 5. Error prevention | Credit fields, file-size/page limits, review-before-apply, and destructive confirmations exist. The planner now rejects completed and in-progress credits above the degree total. Requirement correctness still depends on manual review. |
| 6. Recognition rather than recall | Field examples, saved estimate inputs, labeled course map, and visible course lists reduce recall. Students still must copy official audit requirements manually. |
| 7. Flexibility and efficiency | Users can search semester names, copy map courses, import/review files, and edit schedules. No scenarios or user-defined plan constraints are available. |
| 8. Aesthetic and minimalist design | Active screens share a phone-first theme and scrollable page layout. The dense course map is specialized and may need usability review on small screens. |
| 9. Help users recover from errors | Load errors have retry actions; malformed imports have actionable messages. Cleanup failures preserve the current view; planner save failures retain the estimate and offer retry. |
| 10. Help and documentation | About copy, README, handover, and task checklist explain current limits. Workday setup and official requirement decisions remain future documentation/work. |

**Implemented usability improvement:** ending a guest preview is now explicit (“End guest preview”), clears the guest's locally persisted schedules and degree-plan inputs, preserves unrelated settings, and reports cleanup failures without leaving the active guest screen. This improves user control and error recovery (heuristics 3 and 9) and reduces ambiguity about the exit action (heuristic 2).

**Additional improvements in this pass:** (1) the planner rejects completed and in-progress credits whose sum exceeds the degree requirement instead of displaying a misleading estimate; (2) a failed save leaves the estimate visible, announces the error to assistive technology, shows a busy indicator while retrying, and offers “Retry saving estimate”. Both behaviors have widget regression tests.

**Final targeted review changes:** course-map term headers and cards expand with larger system text, with a passing 180% text-scale regression test. Inactive dependency connectors use a darker color for stronger visibility. Synthetic XLSX and public PDF imports were opened and reviewed on the emulator without applying data.

## Final visual redesign update — 4 December 2026

The active app now uses the supplied Graduate wordmark and G-cap asset, a centralized green/teal/blue/navy Material 3 theme, consistent cards/forms/navigation, and branded Android launch/icon assets. Upstream changes from `ff12020`, `9d773ba`, and `d7e0156` were manually integrated into the working tree: this includes the upstream G-cap asset and staircase illustration, responsive sign-in/guest entry, semester timeline preview, and clearer saved-schedule presentation. The upstream asset bytes match the local registered `assets/brand/graduate-mark.png`. The schedule list's New schedule control remains inline so it does not cover the saved-data footer. The degree planner's optional course-code helper copy wraps for large text. Manual flowchart and course-map editing behavior remains in place. This is a source-level integration, not a Git merge; the local branch remains four commits behind its last fetched `origin/main` ref.

Pixel 7 screenshots are retained locally in `screenshots/ui-redesign/` but excluded from the GitHub commit because some show guest-session schedule data. Fresh formatting (49 files), `flutter analyze --no-pub`, and `flutter build apk --debug --no-pub` passed on Flutter 3.50.0 / Dart 3.14.0. Four final brand/cover/timeline tests passed in an isolated harness; the earlier 10-test redesign harness includes the 1.3 degree-planner text-scale case. The full repository test command remains blocked before discovery by the PDFium native toolchain requirement. After reboot and in-place install of the integrated APK, the emulator showed both pre-existing schedules. Guest preview remains active and font scale is 1.0. Google sign-in was not performed.

## Changes made in this audit

- Added `GoogleAuth.endGuestSession()` and wired it into the guest exit action; cleanup snapshots and restores planning data if a removal fails part-way through.
- Added test injection for `GoogleAuth` to `AuthGate` for focused lifecycle coverage.
- Added regression tests for successful guest cleanup, unrelated preference preservation, subsequent guest isolation, and preserving both records after cleanup failure; updated the existing guest widget test for the clearer exit label.
- Added cross-field credit validation and a visible, accessible retry path for failed degree-plan saves, with widget tests for both behaviors.
- Improved inactive course-map connector contrast and scaled course-map cards/term headers for larger text; added the 180% widget regression test.
- Corrected the sign-in privacy copy, Google sign-in documentation, handover, and README about persistence and import behavior.
- Updated Android Gradle Plugin from 9.1.0 to 9.1.1 after local Flutter 3.50.0 rejected 9.1.0.
- Added this readiness report and the dependency, test, and handoff reports.

## Demonstration and submission decision

The project is **buildable and suitable for a class prototype demonstration**. The Pixel 7 guest preview and two saved schedules remain intact after the in-place update. The integrated sign-in cover, guest action, live My goals timeline, Semesters list, Course map, and degree planner were inspected. Four focused brand/cover/timeline tests passed, and the previous 10-test redesign suite included the 1.3 planner case. Fresh format, analysis, and Android debug build passed on Flutter 3.50.0 / Dart 3.14.0; the workflow pin is 3.47.7. The full Windows app test command still stops before discovery at the PDFium native hook. This working tree has not been verified by a new hosted GitHub Actions run.

The project is **not ready as a finished LSU graduation-planning product**. For the class demonstration, explain that it is not connected to Workday and its estimates are not official advising. The previously recorded GitHub Actions run passed on commit `3e5277d8`; it predates the fetched `origin/main` updates and current uncommitted work. A fresh `git fetch` attempt failed with a local address-resolution thread error; the last known `origin/main` is `763bedc`. Workday approval, authoritative requirements/adviser validation, student-data privacy review, OAuth setup, spoken TalkBack and broader accessibility testing, full PDFium test execution, and hosted CI for this exact working tree remain unfinished.
