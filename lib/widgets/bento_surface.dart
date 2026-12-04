import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../utils/finance_ui.dart';

enum BentoTint { neutral, sky, mint, coral, yellow }

/// Gradient mesh backdrop matching the 10-token Neo-Brutalism × Glassmorphism palette.
class BentoCanvas extends StatelessWidget {
  const BentoCanvas({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B1120), Color(0xFF0F172A)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFCE0),
                  Color(0xFFDDF5EE),
                  Color(0xFFD6EEFF),
                  Color(0xFFFCE7EE),
                ],
                stops: [0.0, 0.35, 0.70, 1.0],
              ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: CustomPaint(
              painter: _MeshBackdropPainter(isDark: isDark),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _MeshBackdropPainter extends CustomPainter {
  const _MeshBackdropPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final blobs = [
      (
        Offset(size.width * 0.12, size.height * 0.12),
        size.shortestSide * 0.68,
        const Color(0xFFFFE600).withValues(alpha: isDark ? 0.12 : 0.45),
      ),
      (
        Offset(size.width * 0.92, size.height * 0.25),
        size.shortestSide * 0.65,
        const Color(0xFF38BDF8).withValues(alpha: isDark ? 0.16 : 0.42),
      ),
      (
        Offset(size.width * 0.15, size.height * 0.60),
        size.shortestSide * 0.66,
        const Color(0xFF34D399).withValues(alpha: isDark ? 0.14 : 0.38),
      ),
      (
        Offset(size.width * 0.85, size.height * 0.88),
        size.shortestSide * 0.65,
        const Color(0xFFF9A8D4).withValues(alpha: isDark ? 0.12 : 0.40),
      ),
    ];

    for (final (center, radius, color) in blobs) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MeshBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Frosted glass Bento card with crisp 2px ink border and hard offset shadow.
class BentoGlassBox extends StatefulWidget {
  const BentoGlassBox({
    super.key,
    required this.child,
    this.tint = BentoTint.neutral,
    this.gradient,
    this.borderRadius = 20,
    this.shadowOffset = 4,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
  });

  final Widget child;
  final BentoTint tint;
  final Gradient? gradient;
  final double borderRadius;
  final double shadowOffset;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  @override
  State<BentoGlassBox> createState() => _BentoGlassBoxState();
}

class _BentoGlassBoxState extends State<BentoGlassBox> {
  bool _pressed = false;

  Color _surfaceColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return switch (widget.tint) {
        BentoTint.neutral => const Color(0xFF1E293B).withValues(alpha: 0.72),
        BentoTint.sky => const Color(0xFF1E3A8A).withValues(alpha: 0.68),
        BentoTint.mint => const Color(0xFF064E3B).withValues(alpha: 0.68),
        BentoTint.coral => const Color(0xFF7F1D1D).withValues(alpha: 0.68),
        BentoTint.yellow => const Color(0xFF713F12).withValues(alpha: 0.72),
      };
    }
    return switch (widget.tint) {
      BentoTint.neutral => Colors.white.withValues(alpha: 0.80),
      BentoTint.sky => const Color(0xFFBAE6FD).withValues(alpha: 0.84),
      BentoTint.mint => const Color(0xFFA7F3D0).withValues(alpha: 0.84),
      BentoTint.coral => const Color(0xFFFECDD3).withValues(alpha: 0.84),
      BentoTint.yellow => const Color(0xFFFFE600).withValues(alpha: 0.90),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onTap != null || widget.onLongPress != null;
    final borderColor = FinanceColors.border(context);
    final shadowColor = FinanceColors.shadow(context);
    final offset = (_pressed && isInteractive) ? 0.0 : widget.shadowOffset;
    final shift = (_pressed && isInteractive) ? 2.0 : 0.0;
    final radius = BorderRadius.circular(widget.borderRadius);

    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      transform: Matrix4.translationValues(shift, shift, 0),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: Offset(offset, offset),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.gradient == null ? _surfaceColor(context) : null,
              gradient: widget.gradient,
              borderRadius: radius,
              border: Border.all(color: borderColor, width: 2),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radius,
                onTap: widget.onTap,
                onLongPress: widget.onLongPress,
                onHighlightChanged: isInteractive
                    ? (val) => setState(() => _pressed = val)
                    : null,
                child: Padding(
                  padding: widget.padding,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.semanticLabel != null) {
      content = Semantics(
        button: isInteractive,
        label: widget.semanticLabel,
        child: content,
      );
    }
    return content;
  }
}

/// Square 2px-bordered icon container used in header, wallets, and transactions.
class BentoIconBadge extends StatelessWidget {
  const BentoIconBadge({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.size = 40,
    this.iconSize = 20,
    this.withShadow = false,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double size;
  final double iconSize;
  final bool withShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: FinanceColors.border(context), width: 2),
        boxShadow: withShadow
            ? [
                BoxShadow(
                  color: FinanceColors.shadow(context),
                  offset: const Offset(2, 2),
                ),
              ]
            : null,
      ),
      child: Icon(icon, color: iconColor, size: iconSize),
    );
  }
}

/// Brutal-glass push button with hard offset shadow and minimum 48dp touch target.
class BentoPushButton extends StatefulWidget {
  const BentoPushButton({
    super.key,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    this.onPressed,
    this.verticalLayout = true,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onPressed;
  final bool verticalLayout;

  @override
  State<BentoPushButton> createState() => _BentoPushButtonState();
}

class _BentoPushButtonState extends State<BentoPushButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final offset = (_pressed && enabled) ? 0.0 : 2.0;
    final shift = (_pressed && enabled) ? 2.0 : 0.0;
    final radius = BorderRadius.circular(10);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      transform: Matrix4.translationValues(shift, shift, 0),
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: enabled
            ? widget.backgroundColor
            : widget.backgroundColor.withValues(alpha: 0.5),
        borderRadius: radius,
        border: Border.all(color: FinanceColors.border(context), width: 2),
        boxShadow: [
          BoxShadow(
            color: FinanceColors.shadow(context),
            offset: Offset(offset, offset),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: widget.onPressed,
          onHighlightChanged:
              enabled ? (v) => setState(() => _pressed = v) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: widget.verticalLayout
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.icon, color: widget.foregroundColor, size: 20),
                      const SizedBox(height: 4),
                      Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: widget.foregroundColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.icon, color: widget.foregroundColor, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: widget.foregroundColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Brutal-minimalist two-bar comparison chart (Masuk vs Keluar).
class BentoBarChart extends StatelessWidget {
  const BentoBarChart({
    super.key,
    required this.income,
    required this.expense,
  });

  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final maxVal = income > expense ? income : expense;
    final incomeFactor =
        maxVal <= 0 ? 0.08 : (income / maxVal).clamp(0.08, 1.0);
    final expenseFactor =
        maxVal <= 0 ? 0.08 : (expense / maxVal).clamp(0.08, 1.0);

    return SizedBox(
      height: 82,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _SingleBar(
              label: 'Masuk',
              factor: incomeFactor,
              fillColor: FinanceColors.income(context),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SingleBar(
              label: 'Keluar',
              factor: expenseFactor,
              fillColor: FinanceColors.expense(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _SingleBar extends StatelessWidget {
  const _SingleBar({
    required this.label,
    required this.factor,
    required this.fillColor,
  });

  final String label;
  final double factor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final border = FinanceColors.border(context);
    final trackBg = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0F172A)
        : Colors.white;

    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: trackBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border, width: 2),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: factor,
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: border, width: 1),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: FinanceColors.slateInk(context),
          ),
        ),
      ],
    );
  }
}
