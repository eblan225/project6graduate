import 'package:material_ui/material_ui.dart';

/// Change these tokens to restyle every schedule screen together.
abstract final class AppStyle {
  static const purple = Color(0xFF5744C9);
  static const coral = Color(0xFFF26879);
  static const background = Color(0xFFF9F8F5);
  static const ink = Color(0xFF251E37);
  static const muted = Color(0xFF625C70);
  static const plum = Color(0xFF332665);
  static const lilac = Color(0xFFEAE6FF);
  static const rule = Color(0xFFDBD7E2);
  static const contentWidth = 760.0;
  static const pagePadding = 24.0;

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    colorScheme: ColorScheme.fromSeed(
      seedColor: purple,
      primary: purple,
      onPrimary: Colors.white,
      secondary: const Color(0xFFA53F50),
      onSurface: ink,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: lilac,
      elevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: purple,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: rule),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE3DFEF)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFEAE6F3)),
      ),
    ),
  );
}

/// Shared responsive page frame. Screen content stays independent of spacing.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppStyle.contentWidth),
      child: ListView(
        padding: const EdgeInsets.all(AppStyle.pagePadding),
        children: children,
      ),
    ),
  );
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppStyle.purple),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppStyle.muted, height: 1.5),
          ),
        ],
      ),
    ),
  );
}
