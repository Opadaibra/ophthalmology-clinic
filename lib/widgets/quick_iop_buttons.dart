import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/examination_constants.dart';

class QuickIOPButtons extends StatelessWidget {
  final int? selectedValue;
  final Function(int) onValueSelected;
  final String eyeLabel;

  const QuickIOPButtons({
    super.key,
    required this.selectedValue,
    required this.onValueSelected,
    required this.eyeLabel,
  });

  Color _getButtonColor(int value) {
    if (value >= ExaminationConstants.iopNormalMin &&
        value <= ExaminationConstants.iopNormalMax) {
      return AppColors.iopNormal;
    } else if (value <= ExaminationConstants.iopWarningMax) {
      return AppColors.iopWarning;
    } else {
      return AppColors.iopDanger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              eyeLabel,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            if (selectedValue != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: _getButtonColor(selectedValue!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$selectedValue mmHg',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: ExaminationConstants.iopValues.map((v) {
            final isSelected = selectedValue == v;
            final btnColor = _getButtonColor(v);
            return GestureDetector(
              onTap: () => onValueSelected(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 38,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected ? btnColor : btnColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? btnColor : btnColor.withOpacity(0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: btnColor.withOpacity(0.4),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$v',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : btnColor,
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
