# Graduate design system

This document describes the shared visual system used by the active, phone-first Flutter app. It uses the supplied Graduate artwork and palette rather than recreating the logo.

## Brand assets

| Asset | Use |
| --- | --- |
| `assets/brand/Graduate-wordmark.png` | Sign-in, welcome, and semester-list identity. |
| `assets/brand/graduate-mark.png` | Sign-in header and reusable app mark, retrieved from `origin/main`. |
| `assets/brand/Graduate.png` | Original supplied G-cap artwork retained for existing native launcher assets and comparison. |
| `assets/brand/color-palette.png` | Original supplied palette reference. |

`GraduateWordmark` and `GraduateMark` in `lib/ui/app_theme.dart` provide reusable, semantically labeled image widgets. Android launcher/adaptive icons, Android launch screen, and iOS app icon variants use the supplied mark. The iOS artwork was updated but not built in this Windows verification environment.

The sign-in hero uses `DegreeCover` from `lib/auth/degree_cover.dart`, an isometric staircase illustration that reinforces the graduation-planning purpose. The mark remains visible above it. The timeline summary on My goals reuses the brand purple, pink, teal, and soft-green tokens while keeping the rest of the active interface on the academic green/teal/blue/navy palette.

## Color tokens

| Token | Hex | Intended use |
| --- | --- | --- |
| `AppStyle.lime` | `#AAC83A` | Small highlight/accent from the supplied interface palette. |
| `AppStyle.green` | `#1E8846` | Positive/completed status and supporting accent. |
| `AppStyle.teal` | `#17664E` | Primary actions, selected navigation, and interactive emphasis. |
| `AppStyle.blue` | `#007CA9` | Secondary action and information accent. |
| `AppStyle.navy` | `#253D77` | Main headings and structural emphasis. |
| `AppStyle.brandPurple` | `#6C5CE8` | Supplied logo artwork; reserved for branding. |
| `AppStyle.brandPink` | `#F16878` | Supplied wordmark accent; reserved for branding. |
| `AppStyle.ink` | `#183342` | Primary body and form text. |
| `AppStyle.secondaryText` | `#52666E` | Supporting text. |
| `AppStyle.background` | `#F4F7F5` | Main page canvas. |
| `AppStyle.surface` | `#FFFFFF` | Cards and controls. |
| `AppStyle.border` | `#DCE7E1` | Quiet outlines and dividers. |
| `AppStyle.softGreen` | `#E8F2EC` | Selected navigation and soft status surfaces. |

Use the `AppStyle` tokens or the active `ThemeData.colorScheme` instead of adding screen-specific colors. Logo colors are not used as arbitrary control colors.

## Typography

The active theme uses the platform Material type scale with dark navy display/headline styles, ink titles/body text, and muted supporting text. Headlines use a stronger weight and slightly tightened tracking; body text uses a more open line height for reading. System text scaling remains enabled. Use theme text styles and avoid fixed-height text containers so larger text can wrap.

## Layout and spacing

- Page content uses `AppPage`: a naturally scrolling `ListView`, 20 logical pixels of page padding, and a 760 logical pixel maximum content width.
- Common card corner radius: 18 logical pixels.
- Common control radius: 14 logical pixels.
- The shared page frame centers content on wider screens and remains full-width on phones.
- Keep a single vertical content scroller on ordinary screens. The course map keeps its two-dimensional pan/zoom surface because users need to inspect a wide prerequisite graph.
- Bottom navigation stays fixed while page content scrolls.

## Shared component styling

`AppStyle.theme` defines Material 3 colors, typography, app bars, cards, inputs, filled/outlined/text buttons, bottom navigation, dialogs, sheets, snack bars, dividers, and list tiles. `EmptyPanel` provides a consistent icon/title/message state. Active forms should use the shared input decoration and validation feedback; destructive actions should retain clear confirmation and recovery paths.

Minimum shared button heights are 48 logical pixels, with 44 pixels for text buttons. Icon-only controls should keep a descriptive tooltip or semantic label. Status must be conveyed with text/icon as well as color.

## Implementation notes

- Main active theme and reusable widgets: `lib/ui/app_theme.dart`.
- Active navigation and guest gating: `lib/main.dart` and `lib/auth/`.
- Active screens: `lib/schedules/`, `lib/planner/`, and `lib/degree_planning/`.
- Older scaffold screens under `lib/screens/` are not part of the current main-tab flow and were not redesigned in this pass.
- Do not remove manual course-map editing or flowchart import/review behavior to achieve visual consistency.

