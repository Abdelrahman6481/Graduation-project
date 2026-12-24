# المرحلة الجديدة: الواجهة بالعربي + الوضع الليلي

> **الخلاصة:** التطبيق والداشبورد بقوا بيشتغلوا بالعربي (من اليمين للشمال) وبالإنجليزي،
> وفيهم وضع ليلي بيتبع الموبايل. اللغة والمظهر بيتغيروا من صفحة **الإعدادات** (زرار الترس)،
> والاختيار بيتحفظ على الجهاز.

Read this if you want to change the wording, add a language, or know what is still
English. Nothing here is deployed and nothing was merged.

## What changed

### 1. Proper localisation, not a translation layer on top

- `l10n.yaml` + `lib/l10n/app_en.arb` + `lib/l10n/app_ar.arb` generate
  `AppLocalizations` through `flutter gen-l10n` (`generate: true` in `pubspec.yaml`).
- 459 strings, the same keys in both files. Arabic is written the way Egyptian
  students, doctors and admins speak: «المواد» للمقررات، «الترم» للفصل الدراسي،
  «الساعات المعتمدة» للكريدت، «الحضور» و«الغياب»، «البريد الإلكتروني» و«كلمة المرور».
- Every screen reads text through one extension: `context.l10n.save`
  (`lib/l10n/l10n.dart`). No screen keeps its own copy of the English text.
- The dashboard has its own ARB (`dashboard/lib/l10n/`) holding only the 112 keys it
  uses, so the two packages stay independent.

### 2. Language follows the phone, or the user's choice

- `AppSettings` (`lib/services/app_settings.dart`, `dashboard/lib/app_settings.dart`)
  stores `app.locale` and `app.themeMode` in `shared_preferences`.
- Defaults are "same as the phone" for both. A student whose phone is Arabic gets
  Arabic on first launch with no setup.
- The picker lives in `lib/pages/settings/settings_page.dart`, reachable from the
  gear icon in the student, admin and instructor app bars, and from the dashboard's
  app bar (`dashboard/lib/settings_dialog.dart`).

### 3. RTL that actually lays out

- Direction comes from the locale, so `Directionality` is `rtl` for Arabic
  automatically. What needed fixing was the code that assumed left-to-right:
  `EdgeInsets.only(left/right:)` → `EdgeInsetsDirectional.only(start/end:)`,
  `EdgeInsets.fromLTRB` → `fromSTEB`, `Alignment.centerLeft/Right` →
  `AlignmentDirectional`, `TextAlign.left/right` → `start/end`,
  `BorderRadius.only(topLeft:...)` → `BorderRadiusDirectional`.
  27 such places across 11 files.
- The dashboard's `Row` with the `NavigationRail` flips by itself, so the rail sits
  on the right in Arabic.

### 4. A real dark theme

- `lib/theme/app_theme.dart` builds the light and dark `ThemeData` from one seed
  colour (the app's red) and sets the component themes that used to be hardcoded:
  app bar, cards, dialogs, inputs, chips, tab bar, snack bars, buttons, dividers,
  navigation bar.
- `themeMode: ThemeMode.system` with `darkTheme` wired in both `main.dart` files.
- Hardcoded colours were replaced with theme colours in 31 files:
  `Colors.white` surfaces → `scaffoldBackgroundColor` / `surface`,
  `Colors.grey[600]`/`[800]`/`black87` text → `onSurfaceVariant` / `onSurface`,
  `Colors.red.shade900` accents → `colorScheme.primary`, and 21 white card and
  container surfaces → `colorScheme.surface`.
- Filled brand surfaces (buttons, headers, the admin app bar) use
  `AppTheme.brandFill(context)`: deep red in **both** themes, because white text
  sits on them and a light red would swallow it. Pink notice boxes use
  `AppTheme.softSurface` / `softBorder` / `onSoftSurface` so they stay readable.

## Adding or changing a string

1. Add the key to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb` (both, always).
2. Run `flutter pub get` (or `flutter gen-l10n`) — the getter appears in
   `lib/l10n/generated/app_localizations.dart`.
3. Use `context.l10n.myKey` in the widget.
4. For the dashboard, add the key to `dashboard/lib/l10n/app_en.arb` and
   `app_ar.arb` too if the dashboard uses it.

`test/localization_test.dart` fails if a key exists in one file and not the other,
if a value is empty, or if an Arabic value is still the English text. That is the
guard against half-translated screens.

## What is still English (and why)

- **Interpolated lines that mix a label with data**, such as
  `Attendance for ${course['name']}` or `Credits: 3`. The label is inside a
  template literal rather than a widget string, so these need ARB placeholders one
  by one. They are the next slice of work, not an oversight.
- **The dashboard's "one step left" setup screen** (the Firebase Web App
  instructions) is developer-facing; it stays English on purpose.
- **Firestore values** are never translated: `Fall`/`Spring`/`Summer`, `All`,
  `BANNED`, status names, and the role strings are data the app writes and reads.
  The ARB has display keys for them (`semesterFall`, `allFilter`, `banned`,
  `statusOpen`, …) for screens that want to show them in Arabic.
- **Firebase Auth error text** from the service is mapped to localised messages by
  `AuthResult.localizedMessage(context.l10n)`; any code added later without a case
  falls back to its English message.

## Checks

- `flutter analyze`: 0 errors, 0 new warnings (the 26 warnings that remain are
  pre-existing unused fields and dead code, untouched).
- `flutter test`: 22 tests, 11 of them new for this phase (ARB parity, Arabic RTL,
  English LTR, saved choice, dark and light backgrounds, brand-colour contrast,
  localised sign-in errors).
- Dashboard: `flutter analyze` clean, 17 tests, 3 new (ARB parity, the Arabic
  settings dialog, dark background).

## Notes for later

- `lib/theme/app_theme.dart` and `dashboard/lib/app_theme.dart` are the same file.
  They are duplicated because the two packages are separate; if the theme grows a
  lot, move it into a small shared package.
- Fonts: Arabic renders with the phone's own Arabic font (Noto on Android). If you
  want one look on every device, bundle a font and set it as `fontFamily` in the
  theme.
