import 'package:material_ui/material_ui.dart';

import '../../services/audio_service.dart';
import '../../state/app_state.dart';
import '../theme/palette.dart';

/// Rounded button with a solid lower edge that sinks when pressed.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    required this.child,
    required this.onPressed,
    this.color = AppColors.primary,
    this.edgeColor = AppColors.primaryDark,
    this.padding = const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
    this.radius = 22,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final Color edgeColor;
  final EdgeInsets padding;
  final double radius;
  final String? semanticLabel;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  static const double _depth = 5;
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _onTap() {
    final app = AppScope.read(context);
    app.audio.play(Sfx.tap);
    app.haptics.select();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      // Otherwise lists merge the button with the text next to it.
      container: true,
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      // The label replaces the text inside instead of repeating it.
      excludeSemantics: widget.semanticLabel != null,
      onTap: enabled ? _onTap : null,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTap: enabled ? _onTap : null,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.45,
          duration: const Duration(milliseconds: 150),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            margin: EdgeInsets.only(
              top: _pressed ? _depth : 0,
              bottom: _pressed ? 0 : _depth,
            ),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(widget.radius),
              boxShadow: [
                BoxShadow(
                  color: widget.edgeColor,
                  offset: Offset(0, _pressed ? 0 : _depth),
                ),
              ],
            ),
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
              child: IconTheme.merge(
                data: const IconThemeData(color: Colors.white),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small white icon button used in headers.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isHighlighted = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) => ChunkyButton(
    color: isHighlighted ? AppColors.accent : AppColors.panel,
    edgeColor: isHighlighted ? AppColors.accentDark : const Color(0xFFB5C6F0),
    padding: const EdgeInsets.all(10),
    radius: 16,
    semanticLabel: label,
    onPressed: onPressed,
    child: Icon(
      icon,
      color: isHighlighted ? Colors.white : AppColors.ink,
      size: 24,
    ),
  );
}
