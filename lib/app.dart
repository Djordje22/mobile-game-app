import 'package:material_ui/material_ui.dart';

import 'config/branding.dart';
import 'state/app_state.dart';
import 'ui/l10n.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/palette.dart';

class GluggleApp extends StatelessWidget {
  const GluggleApp({required this.state, super.key});

  final AppState state;

  static final ThemeData _theme = buildTheme();

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: ListenableBuilder(
      listenable: state,
      builder: (context, home) => MaterialApp(
        title: Branding.appName,
        debugShowCheckedModeBanner: false,
        theme: _theme,
        locale: GameLanguage.byCode(state.save.language)?.locale,
        supportedLocales: GameLanguage.locales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        // Larger system text helps, but beyond this the panels overflow.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15,
          child: child!,
        ),
        home: home,
      ),
      child: const HomeScreen(),
    ),
  );
}
