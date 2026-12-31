import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../l10n.dart';
import '../theme/palette.dart';
import 'common.dart';

/// Lets the player pick the language. Every language is written in its own
/// words, so that a wrong pick is easy to undo.
class LanguagePanel extends StatelessWidget {
  const LanguagePanel({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    void pick(String code) {
      app.setLanguage(code);
      onClose();
    }

    return OverlayPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelTitle(context.l10n.language),
          const SizedBox(height: 8),
          Flexible(
            child: Material(
              type: MaterialType.transparency,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _Choice(
                      text: context.l10n.automatic,
                      isSelected:
                          GameLanguage.byCode(app.save.language) == null,
                      onTap: () => pick(''),
                    ),
                    for (final language in GameLanguage.values)
                      _Choice(
                        text: language.nativeName,
                        isSelected: language.code == app.save.language,
                        onTap: () => pick(language.code),
                      ),
                  ],
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: onClose,
            child: Text(
              context.l10n.close,
              style: const TextStyle(fontSize: 17),
            ),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    selected: isSelected,
    selectedTileColor: AppColors.primary.withValues(alpha: 0.12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    title: Text(
      text,
      style: TextStyle(
        fontSize: 18,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        color: AppColors.ink,
      ),
    ),
    trailing: isSelected
        ? const Icon(Icons.check_rounded, color: AppColors.primary)
        : null,
    onTap: onTap,
  );
}
