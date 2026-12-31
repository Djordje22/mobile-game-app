import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../update/update_controller.dart';
import '../l10n.dart';
import '../theme/palette.dart';
import 'chunky_button.dart';
import 'common.dart';

/// Tells the player about a new version and installs it.
class UpdatePanel extends StatelessWidget {
  const UpdatePanel({required this.updates, super.key});

  final UpdateController updates;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: updates,
    builder: (context, _) {
      final info = updates.info;
      final phase = updates.phase;
      final isBusy = phase == UpdatePhase.downloading;
      return OverlayPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.rocket_launch_rounded,
              size: 56,
              color: AppColors.primary,
            ),
            const SizedBox(height: 10),
            PanelTitle(context.l10n.updateTitle),
            const SizedBox(height: 4),
            PanelText(
              info == null
                  ? context.l10n.updateBodyPlain
                  : context.l10n.updateVersion(info.versionName),
            ),
            if (info != null && info.notes.isNotEmpty) ...[
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final note in info.notes) _Note(text: note),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (isBusy)
              _Progress(value: updates.progress)
            else ...[
              if (_hint(context.l10n, phase) case final hint?) ...[
                PanelText(hint),
                const SizedBox(height: 14),
              ],
              ChunkyButton(
                color: AppColors.mint,
                edgeColor: AppColors.mintDark,
                onPressed: () => unawaited(updates.update()),
                child: Text(switch (phase) {
                  UpdatePhase.needsPermission => context.l10n.updatePermission,
                  UpdatePhase.ready => context.l10n.updateInstall,
                  UpdatePhase.failed => context.l10n.updateRetry,
                  _ => context.l10n.updateNow,
                }),
              ),
              if (!updates.isRequired)
                TextButton(
                  onPressed: updates.dismiss,
                  child: Text(
                    context.l10n.updateLater,
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
            ],
          ],
        ),
      );
    },
  );

  String? _hint(AppLocalizations l10n, UpdatePhase phase) => switch (phase) {
    UpdatePhase.needsPermission => l10n.updatePermissionHint,
    UpdatePhase.failed => l10n.updateFailed,
    UpdatePhase.ready => l10n.updateInstallHint,
    _ when updates.isRequired => l10n.updateRequired,
    _ => null,
  };
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Icon(
            Icons.water_drop_rounded,
            size: 15,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
      ],
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 18,
          color: AppColors.mint,
          backgroundColor: const Color(0xFFE3EAFB),
        ),
      ),
      const SizedBox(height: 10),
      PanelText('${context.l10n.updateDownloading} ${(value * 100).round()}%'),
      const SizedBox(height: 12),
    ],
  );
}
