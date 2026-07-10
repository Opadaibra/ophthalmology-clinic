import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/examination_constants.dart';
import 'quick_select_buttons.dart';

class QuickVAButtons extends StatelessWidget {
  final String? selectedValue;
  final Function(String) onValueSelected;
  final String label;

  const QuickVAButtons({
    super.key,
    required this.selectedValue,
    required this.onValueSelected,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return QuickSelectButtons<String>(
      values: ExaminationConstants.vaValues,
      selectedValue: selectedValue,
      onValueSelected: onValueSelected,
      label: label,
      displayFunction: (v) => v,
      selectedColor: AppColors.primary,
      buttonHeight: 32,
      buttonMinWidth: 60,
    );
  }
}
