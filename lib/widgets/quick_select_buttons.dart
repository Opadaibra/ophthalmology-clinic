import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class QuickSelectButtons<T> extends StatelessWidget {
  final List<T> values;
  final T? selectedValue;
  final Function(T) onValueSelected;
  final String label;
  final String Function(T) displayFunction;
  final Color? selectedColor;
  final double buttonHeight;
  final double? buttonMinWidth;
  final int crossAxisCount;
  final bool scrollable;
  final bool wrap;

  const QuickSelectButtons({
    super.key,
    required this.values,
    required this.selectedValue,
    required this.onValueSelected,
    required this.label,
    required this.displayFunction,
    this.selectedColor,
    this.buttonHeight = 34,
    this.buttonMinWidth,
    this.crossAxisCount = 6,
    this.scrollable = true,
    this.wrap = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: values.map((v) {
            final isSelected = selectedValue == v;
            final display = displayFunction(v);
            return GestureDetector(
              onTap: () => onValueSelected(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: buttonHeight,
                constraints: BoxConstraints(minWidth: buttonMinWidth ?? 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (selectedColor ?? AppColors.primary)
                      : AppColors.unselectedButton,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? (selectedColor ?? AppColors.primary)
                        : AppColors.border,
                    width: isSelected ? 1.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: (selectedColor ?? AppColors.primary).withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  display,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
