import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../update/update_controller.dart';
import '../strings.dart';
import '../theme/palette.dart';
import '../widgets/chunky_button.dart';
import '../widgets/common.dart';
import '../widgets/update_panel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                children: [
                  Row(
                    children: [
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        label: Strings.home,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        Strings.settings,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Material(
                    color: AppColors.panel,
                    borderRadius: BorderRadius.circular(28),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _Toggle(
                          icon: Icons.volume_up_rounded,
                          title: Strings.sound,
                          value: app.save.sound,
                          onChanged: app.setSound,
                        ),
                        _Toggle(
                          icon: Icons.vibration_rounded,
                          title: Strings.haptics,
                          value: app.save.haptics,
                          onChanged: app.setHaptics,
                        ),
                        _Toggle(
                          icon: Icons.interests_rounded,
                          title: Strings.colorblind,
                          subtitle: Strings.colorblindHint,
                          value: app.save.colorblind,
                          onChanged: app.setColorblind,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _UpdateRow(updates: app.updates),
                  Text(
                    '${Strings.version} ${app.versionName}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: app.backdrop.inkSoft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Checks for a new version on demand.
class _UpdateRow extends StatefulWidget {
  const _UpdateRow({required this.updates});

  final UpdateController updates;

  @override
  State<_UpdateRow> createState() => _UpdateRowState();
}

class _UpdateRowState extends State<_UpdateRow> {
  bool _hasChecked = false;

  Future<void> _check() async {
    final updates = widget.updates;
    if (!updates.hasUpdate) await updates.check();
    if (!mounted) return;
    setState(() => _hasChecked = true);
    if (!updates.hasUpdate) return;
    updates.showPrompt();
    unawaited(
      showDialog<void>(
        context: context,
        barrierColor: Colors.transparent,
        useSafeArea: false,
        builder: (dialog) => _UpdateDialog(updates: updates),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final updates = widget.updates;
    if (!updates.isSupported) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: updates,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: ChunkyButton(
          color: AppColors.panel,
          edgeColor: const Color(0xFFAFC1EF),
          onPressed: updates.isChecking ? null : () => unawaited(_check()),
          child: Text(switch (updates) {
            UpdateController(isChecking: true) => Strings.checking,
            UpdateController(hasUpdate: true) => Strings.updateTitle,
            _ when _hasChecked => Strings.upToDate,
            _ => Strings.checkUpdates,
          }, style: const TextStyle(color: AppColors.ink, fontSize: 18)),
        ),
      ),
    );
  }
}

/// The update panel as a dialog that closes when the player picks "Later".
class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog({required this.updates});

  final UpdateController updates;

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  @override
  void initState() {
    super.initState();
    widget.updates.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.updates.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (!widget.updates.shouldPrompt) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: UpdatePanel(updates: widget.updates),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: Icon(icon, color: AppColors.primary),
    title: Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
    ),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: const TextStyle(color: AppColors.inkSoft)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
    value: value,
    onChanged: onChanged,
  );
}
