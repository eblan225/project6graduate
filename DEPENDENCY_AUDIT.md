# Dependency audit

**Checked:** 4 December 2026<br>
**Local SDK:** Flutter 3.50.0, Dart 3.14.0<br>
**CI SDK:** Flutter 3.47.7 (from `.github/workflows/flutter-ci.yml`)

## Commands and coverage

- `flutter pub outdated` completed and reported direct and transitive versions behind the latest compatible versions.
- `flutter pub audit` was attempted but the installed Flutter SDK has no `pub audit` subcommand. This is not a successful automated vulnerability scan.
- Public Flutter package advisories were checked for the resolved Android shared-preferences and file-selector plugins. This is a scoped advisory check, not a full SBOM/security certification.

## Direct dependencies

| Package | Locked version | Reported upgradable | Decision |
| --- | ---: | ---: | --- |
| `material_ui` | 1.10.0 | 1.12.0 | Kept. The app relies on the Material widget API; a package update was not necessary to fix the findings and would add unrelated UI compatibility risk. |
| `shared_preferences` | 2.5.6 | Up to date | Kept. Current repositories use `SharedPreferencesAsync`; this is lightweight prototype storage, not secure or durable storage. |
| `cupertino_icons` | 1.0.9 | 2.0.0 | Kept. Latest is a major version; no need to take that migration during this readiness pass. |
| `google_sign_in` | 7.2.0 | Up to date | Kept. Platform client IDs and OAuth registration remain required before real sign-in testing. |
| `google_sign_in_web` | 1.1.3 | Up to date | Kept; web OAuth remains unconfigured. |
| `file_selector` | 1.1.0 | Up to date | Kept. Android implementation is resolved transitively at 0.5.2+11, beyond the fixed version for the known filename advisory. |
| `file_selector_web` | 0.9.5 | Up to date | Kept. |
| `archive` | 4.6.0 | 4.7.1 | Kept. A minor update is available; no issue found that requires changing the parser dependency in this pass. |
| `xml` | 7.1.0 | 7.2.0 | Kept. Small compatible update available; not required for a fix. |
| `pdfrx` | 2.12.0 | 2.13.1; latest 3.2.0 | Kept. The latest release is a major version. PDF parsing is sensitive to API/runtime behavior; the local Windows PDFium hook is blocked by the missing C++ toolchain, so a major migration is not a safe blind update. |

Development dependency `flutter_lints` 6.0.0 and `shared_preferences_platform_interface` 2.4.2 were reported up to date for the selected constraints.

## Relevant transitive packages and advisories

- `shared_preferences_android` 2.5.4: the Flutter advisory [GHSA-3hpf-ff72-j67p](https://github.com/flutter/packages/security/advisories/GHSA-3hpf-ff72-j67p) affects 2.3.3 and identifies 2.3.4 as fixed. The locked 2.5.4 version is above the fixed version; no dependency change was needed.
- `file_selector_android` 0.5.2+11: the Flutter advisory [GHSA-r465-vhm9-7r5h](https://github.com/flutter/packages/security/advisories/GHSA-r465-vhm9-7r5h) identifies affected releases through 0.5.1+11 and a fix at 0.5.1+12. The locked version is above the fixed version; no dependency change was needed.
- The latest local Flutter dependency resolution selected `shared_preferences_android` 2.5.4 and `file_selector_android` 0.5.2+11, so it did not move either package below its fixed version. The security finding is resolved by the current lockfile versions; this pass kept the lockfile unchanged.
- Other transitive packages also have newer compatible releases according to `flutter pub outdated` (including `image`, `jni`, `pdfium_dart`, `pdfium_flutter`, `shared_preferences_foundation`, and platform plugins). No package update was performed solely to remove the outdated report; Flutter CI should be rerun after any future coordinated update.

## Toolchain and lockfile

- App constraint: Dart `^3.13.5`; workflow pin: Flutter 3.47.7. The final local formatter, analyzer, and Android debug APK build were run with the exact pinned Flutter 3.47.7 / Dart 3.13.5 toolchain.
- Android Gradle Plugin moved from 9.1.0 to 9.1.1 because Flutter 3.50.0 refused to build with 9.1.0. The Android debug build then completed. Flutter 3.50.0 warned that Gradle 9.3.1, AGP 9.1.1, and Kotlin 2.4.10 will need future upgrades; those warnings were not build failures.
- No pub package versions or constraints were intentionally upgraded. `pubspec.lock` is kept at the repository's resolved baseline; local Flutter 3.50.0 dependency resolution attempted to advance some transitive lock entries, and those generated changes were discarded because they were not intended dependency updates.

## Final check in this readiness pass

- `flutter analyze` completed with `No issues found!` on Flutter 3.47.7 / Dart 3.13.5.
- Android debug APK built successfully with Flutter 3.47.7. The existing Pixel 7 AVD remained open with its guest data intact.
- The latest recorded GitHub Actions run passed on the previous main commit; it predates this uncommitted working tree.
- The two advisory-fixed versions above were checked in `pubspec.lock`; the full app dependency graph was not scanned with a dedicated vulnerability database because `flutter pub audit` is unavailable in this SDK.
