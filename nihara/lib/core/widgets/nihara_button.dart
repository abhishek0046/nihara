import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Custom button — replaces Material ElevatedButton / TextButton.
/// Supports primary (filled), secondary (outlined), and text variants.
enum NiharaButtonVariant { primary, secondary, text }

class NiharaButton extends StatefulWidget {
  const NiharaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = NiharaButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final NiharaButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final double? height;

  @override
  State<NiharaButton> createState() => _NiharaButtonState();
}

class _NiharaButtonState extends State<NiharaButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onPressed == null || widget.isLoading;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: GestureDetector(
        onTapDown: isDisabled ? null : (_) => _scaleController.forward(),
        onTapUp: isDisabled
            ? null
            : (_) {
                _scaleController.reverse();
                widget.onPressed?.call();
              },
        onTapCancel: isDisabled ? null : () => _scaleController.reverse(),
        child: AnimatedContainer(
          duration: AppSpacing.animFast,
          height: widget.height ?? AppSpacing.buttonHeight,
          width: widget.isFullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: widget.isFullWidth ? 0 : AppSpacing.buttonPaddingH,
          ),
          decoration: _buildDecoration(isDisabled),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.variant == NiharaButtonVariant.primary
                            ? AppColors.surface
                            : AppColors.textPrimary,
                      ),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: 18,
                          color: _textColor(isDisabled),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Text(
                        widget.label,
                        style: AppTypography.button.copyWith(
                          color: _textColor(isDisabled),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration(bool isDisabled) {
    switch (widget.variant) {
      case NiharaButtonVariant.primary:
        return BoxDecoration(
          color: isDisabled ? AppColors.disabled : AppColors.textPrimary,
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        );
      case NiharaButtonVariant.secondary:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          border: Border.all(
            color: isDisabled ? AppColors.disabled : AppColors.textPrimary,
            width: 1.5,
          ),
        );
      case NiharaButtonVariant.text:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        );
    }
  }

  Color _textColor(bool isDisabled) {
    if (isDisabled) return AppColors.disabled;
    switch (widget.variant) {
      case NiharaButtonVariant.primary:
        return AppColors.surface;
      case NiharaButtonVariant.secondary:
      case NiharaButtonVariant.text:
        return AppColors.textPrimary;
    }
  }
}
