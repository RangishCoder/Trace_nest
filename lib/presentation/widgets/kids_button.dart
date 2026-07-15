import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';

// ─────────────────────────────────────────────
//  KidsButton – large pill-shaped flat button
//  with solid 3D shadow offset (no gradients)
// ─────────────────────────────────────────────
class KidsButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color shadowColor;
  final Color textColor;
  final double? width;
  final IconData? icon;

  const KidsButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.btnPrimary,
    this.shadowColor = AppColors.borderRed,
    this.textColor = AppColors.textOnDark,
    this.width,
    this.icon,
  });

  @override
  State<KidsButton> createState() => _KidsButtonState();
}

class _KidsButtonState extends State<KidsButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(_) {
    setState(() => _pressed = true);
    _controller.forward();
  }

  void _onTapUp(_) {
    setState(() => _pressed = false);
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _pressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (_, child) =>
            Transform.scale(scale: _scaleAnim.value, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          width: widget.width,
          constraints: const BoxConstraints(
            minWidth: AppSizes.btnMinWidth,
            minHeight: AppSizes.btnHeight,
          ),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(AppSizes.radiusPill),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: widget.shadowColor,
                      offset: const Offset(0, 5),
                      blurRadius: 0,
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.lg, vertical: AppSizes.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: widget.textColor, size: 26),
                  const SizedBox(width: AppSizes.sm),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: AppSizes.fontMd,
                    fontWeight: FontWeight.w800,
                    color: widget.textColor,
                    letterSpacing: 0.3,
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

// ─────────────────────────────────────────────
//  KidsIconButton – round icon button
// ─────────────────────────────────────────────
class KidsIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color shadowColor;
  final Color iconColor;
  final double size;

  const KidsIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.color = AppColors.btnSecondary,
    this.shadowColor = AppColors.borderBlue,
    this.iconColor = AppColors.textOnDark,
    this.size = AppSizes.iconBtnSize,
  });

  @override
  State<KidsIconButton> createState() => _KidsIconButtonState();
}

class _KidsIconButtonState extends State<KidsIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _s;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 80));
    _s = Tween<double>(begin: 1.0, end: 0.90).animate(_c);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _c.forward(),
      onTapUp: (_) {
        _c.reverse();
        widget.onTap();
      },
      onTapCancel: () => _c.reverse(),
      child: AnimatedBuilder(
        animation: _s,
        builder: (_, child) =>
            Transform.scale(scale: _s.value, child: child),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.shadowColor,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Icon(widget.icon,
              color: widget.iconColor, size: widget.size * 0.5),
        ),
      ),
    );
  }
}
