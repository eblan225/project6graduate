# Graduate UI redesign report

**Date:** 4 December 2026<br>
**Branch:** `main`<br>
**Target:** Pixel 7 emulator, Android, portrait<br>
**Scope:** Active Flutter screens and shared theme; no data model or Workday integration rewrite.

## Visual identity

- Adopted the palette provided in the user's Downloads and included the original palette reference, standalone G cap, and full Graduate! wordmark in `assets/brand/`. Fetched and integrated upstream `graduate-mark.png` and the `DegreeCover` staircase illustration. The G-cap sits in the sign-in header; the illustration is the primary sign-in hero. Its bytes match the supplied G-cap image.
- Built a centralized Material 3 theme with reusable palette, typography, page-width, spacing, card/control radii, form, button, navigation, dialog, sheet, and snackbar styles.
- Applied the academic green/teal/blue/navy colors to the app UI and kept the supplied purple/pink/navy logo colors in brand artwork.
- Updated Android launcher/adaptive icon and launch screen, plus iOS app icon variants and display name. iOS was not built in this environment.
- Added semantically labeled `GraduateMark` and `GraduateWordmark` widgets.

## Screens redesigned or brought onto the shared system

- Sign-in and guest entry: responsive staircase illustration, visible G-cap identity, primary guest action, clear Google setup status, and device-only data disclosure; the guest-preview header retains its explicit exit action.
- My goals/welcome: branded start, clearer major/program-length setup, and a live semester progress summary that updates its estimated final term as a start year is entered.
- Semesters: clear page title, saved-count label, search, more direct lead-in, prominent inline “New schedule” action, degree-map upload/view card, and more scannable saved-semester cards.
- Schedule detail/create: shared buttons, fields, colors, and card/list styling. The active detail view retains Classes/Calendar, class edit, remove, and add actions.
- Course map: themed course cards and semester lanes, clearer course status icons/tooltips, stronger inactive prerequisite connector contrast, and text-scale-aware card/header sizing.
- Degree credit planner: section hierarchy, warning notice, progress visualization and accessible progress description, clearer optional course-code comparison, existing save/retry feedback, and helper text that wraps at larger system text sizes.
- Android launch screen and app icon; supplied brand artwork is also used on the entry and welcome surfaces.

The shared theme also affects dialogs, menus, empty states, and loading/error states in active flows. No separate redesign was applied to inactive legacy screens under `lib/screens/`.

There is no separate Settings screen in the active navigation. Major/program-length and start-term preferences are collected on My goals and are session-only.

## Interaction and scrolling changes

- Replaced the schedule-list floating “New schedule” button with an inline full-width action after the introduction. This prevents it covering the saved-on-device footer when scrolling to the end of the list.
- Kept ordinary screens on the existing single vertical `ListView` page frame and left fixed bottom navigation in place. Did not add nested vertical scrollers or expansion behavior.
- Kept the course map's `InteractiveViewer` pan/zoom interaction for its wide multi-semester graph. Existing drag/edit, prerequisite, review, and schedule-copy behavior remains in the code and the course-map widget tests.
- Kept schedule detail's add/edit/delete and calendar-preview behavior, and kept manual flowchart file import/review and course-map editing paths intact.

## Accessibility and responsive checks

- Added semantic labels to supplied logo images and an accessible label/value for degree credit progress.
- Course status remains indicated by icon/text as well as color. Existing error announcements and save/loading feedback remain active.
- Shared controls use 48-pixel minimum button heights and consistent focus/error borders. Text uses the platform scale; course-map cards/headers have a large-text widget regression test.
- The degree-planner optional course-code helper messages now allow two lines; at Android's temporary 1.3 font scale both instructions visibly wrap instead of truncating. The emulator font scale was restored to 1.0 afterward.
- Captured and visually inspected Pixel 7 portrait screenshots at the default 1.0 scale and at temporary 1.3 scale. Ordinary vertical scrolling exposed the saved schedule rows/footer; course-map pan surface showed adjacent columns and dependency arrows.
- TalkBack speech, complete WCAG contrast, smaller physical devices, iOS, and every inactive/error/empty state were not fully audited. The emulator screenshots and widget tests are evidence for the inspected screens only, not a conformance claim.

## Preserved application behavior

- Guest preview, existing guest-exit cleanup, and locally saved schedules.
- Semester creation/detail, manual class entry and editing, class removal, and calendar notes preview.
- Manual course-map editing, course status, prerequisite/co-requisite representation, sequencing review, and schedule creation from map courses.
- Flowchart upload/review and manual review of imports; no Workday API or Workday credentials were added.
- Degree-credit calculations, validation, local persistence, and save retry/error behavior.

The Pixel 7 AVD was recovered with an ADB server restart and normal Android reboot; no cold boot or data wipe was needed. The final APK was installed with `adb install -r --no-streaming`, preserving application data. After opening guest preview, the Semesters page still displayed the two pre-existing schedules. The guest preview remains active; no schedule or preference data was deleted.

## Screenshots

Pixel 7 captures are stored locally under `screenshots/ui-redesign/` for review. They are not included in the GitHub commit because some show the guest session's saved schedules. The local files include:

- `before-home.png` — original schedule-list baseline.
- `after-final-launch.png` — branded sign-in/guest entry from the previously installed APK, before the latest GitHub mark promotion.
- `after-semesters.png` — active guest preview, degree-map card, and both saved schedules.
- `after-course-map.png` — course-map lanes, status warning, and dependency arrows.
- `after-degree-plan.png` — degree planner at default 1.0 text scale.
- `after-degree-plan-large-text.png` — degree planner at temporary 1.3 text scale, with wrapping course-code instructions.
- `large-text-semesters.png` — Semesters screen at temporary 1.3 text scale, showing natural vertical scrolling.
- `after-schedule-detail.png` — existing four-class schedule detail.
- `after-recovered-sign-in.png` — latest installed APK showing the promoted G-cap sign-in graphic.
- `after-recovery-guest.png` — successful guest entry and My goals screen.
- `after-recovery-semesters-scrolled.png` — both original saved schedules after reboot and APK update.
- `after-recovery-course-map-panned.png` — later semester columns after horizontal panning.
- `after-recovery-degree-plan.png` and `after-recovery-degree-plan-scrolled.png` — planner fields and its scrollable timing/calculation controls.
- `after-integrated-sign-in.png` — upstream staircase cover with the G-cap mark and primary guest action.
- `after-integrated-goals.png` and `after-integrated-timeline-preview.png` — semester timeline before and after entering a start year.
- `after-integrated-semesters-scrolled.png` — updated saved-count/card styling with both original schedules.
- `after-integrated-course-map-panned.png` — course-map behavior on the integrated APK.
- `after-integrated-degree-plan.png` and `after-integrated-degree-plan-scrolled.png` — planner opened and scrolled on the integrated APK.

## Verification

- The GitHub Actions workflow pins Flutter 3.47.7. Fresh local format, analysis, and Android-build checks for the final mark change used Flutter 3.50.0 / Dart 3.14.0.
- Formatting check: 47 Dart files, no changes needed.
- `flutter analyze --no-pub`: passed with no issues.
- Focused temporary harness: three branding/cover tests and one timeline behavior test passed after integrating upstream changes. Earlier, the redesign regression set of 10 branding, course-map, and degree-planner widget tests passed. These PDFium-free harness runs do not verify the complete app dependency graph or PDFium runtime.
- Full repository `flutter test --reporter expanded`: blocked before test discovery because `pdfium_dart` needs the missing Visual Studio `Microsoft.VisualStudio.Component.VC.Tools.x86.x64` component on this Windows host.
- `flutter build apk --debug --no-pub`: passed after integration and was installed in place on the recovered Pixel 7 using `adb install -r --no-streaming`. Guest preview was entered successfully; both schedules remain present.
- Manual visual checks: sign-in/guest entry, My goals, Semesters and saved records, Schedule detail, Course map, and degree planner. The schedule/detail and map screens were inspected without saving edits.
- Scrolling checks: My goals scrolls to the start-year and continue fields; Semesters scrolls to saved schedule rows/footer; course map pans horizontally to later terms; degree planner scrolls through timing and calculation controls. Font scale is 1.0.

