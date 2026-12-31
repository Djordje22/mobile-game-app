import 'package:material_ui/material_ui.dart';

import 'config/branding.dart';
import 'state/app_state.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/palette.dart';

class GluggleApp extends StatelessWidget {
  const GluggleApp({required this.state, super.key});

  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: MaterialApp(
      title: Branding.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomeScreen(),
    ),
  );
}
