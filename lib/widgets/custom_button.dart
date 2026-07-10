import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

enum ButtonType { primary, secondary, success, danger, warning, info }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final bool isFullWidth;
  final IconData? icon;
  final bool isLoading;
  final bool isOutlined;
  final double? width;
  final EdgeInsets? padding;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.isFullWidth = false,
    this.icon,
    this.isLoading = false,
    this.isOutlined = false,
    this.width,
    this.padding,
    this.borderRadius = 8,
  });

  Color get _bgColor {
    if (isOutlined) return Colors.transparent;
    return switch (type) {
      ButtonType.primary => AppColors.primary,
      ButtonType.secondary => AppColors.textSecondary,
      ButtonType.success => AppColors.success,
      ButtonType.danger => AppColors.danger,
      ButtonType.warning => AppColors.warning,
      ButtonType.info => AppColors.info,
    };
  }

  Color get _fgColor {
    if (isOutlined) {
      return switch (type) {
        ButtonType.primary => AppColors.primary,
        ButtonType.secondary => AppColors.textSecondary,
        ButtonType.success => AppColors.success,
        ButtonType.danger => AppColors.danger,
        ButtonType.warning => AppColors.warning,
        ButtonType.info => AppColors.info,
      };
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final btn = isOutlined
        ? OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: _fgColor,
              side: BorderSide(color: _fgColor, width: 1.5),
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            child: _buildChild(),
          )
        : ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: _bgColor,
              foregroundColor: _fgColor,
              elevation: onPressed == null ? 0 : 2,
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            child: _buildChild(),
          );

    if (isFullWidth || width != null) {
      return SizedBox(width: isFullWidth ? double.infinity : width, child: btn);
    }
    return btn;
  }

  Widget _buildChild() {
    if (isLoading) {
      return SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: isOutlined ? _fgColor : Colors.white,
        ),
      );
    }
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
