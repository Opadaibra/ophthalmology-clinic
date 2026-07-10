import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class QuickNumberPad extends StatelessWidget {
  final double? displayValue;
  final String label;
  final String unit;
  final Function(double) onValueSelected;
  final List<double> values;
  final int columns;

  const QuickNumberPad({
    super.key,
    required this.displayValue,
    required this.label,
    required this.unit,
    required this.onValueSelected,
    required this.values,
    this.columns = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (displayValue != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryVeryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${displayValue!.toStringAsFixed(displayValue! % 1 == 0 ? 0 : 2)} $unit',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: values.map((v) {
            final isSelected = displayValue == v;
            return GestureDetector(
              onTap: () => onValueSelected(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 44,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.unselectedButton,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(2),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
