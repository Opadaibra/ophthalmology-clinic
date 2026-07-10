import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/examination_constants.dart';
import 'quick_select_buttons.dart';
import 'quick_va_buttons.dart';

// بيانات عين واحدة
class EyeData {
  String? ucvaFar;
  String? ucvaNear;
  String? presentingVaFar;
  String? presentingVaNear;
  double? autoSph;
  double? autoCyl;
  double? autoAxis;
  double? subjectiveSph;
  double? subjectiveCyl;
  double? subjectiveAxis;
  double? add;

  EyeData({
    this.ucvaFar,
    this.ucvaNear,
    this.presentingVaFar,
    this.presentingVaNear,
    this.autoSph,
    this.autoCyl,
    this.autoAxis,
    this.subjectiveSph,
    this.subjectiveCyl,
    this.subjectiveAxis,
    this.add,
  });

  EyeData copyWith({
    String? ucvaFar,
    String? ucvaNear,
    String? presentingVaFar,
    String? presentingVaNear,
    double? autoSph,
    double? autoCyl,
    double? autoAxis,
    double? subjectiveSph,
    double? subjectiveCyl,
    double? subjectiveAxis,
    double? add,
  }) {
    return EyeData(
      ucvaFar: ucvaFar ?? this.ucvaFar,
      ucvaNear: ucvaNear ?? this.ucvaNear,
      presentingVaFar: presentingVaFar ?? this.presentingVaFar,
      presentingVaNear: presentingVaNear ?? this.presentingVaNear,
      autoSph: autoSph ?? this.autoSph,
      autoCyl: autoCyl ?? this.autoCyl,
      autoAxis: autoAxis ?? this.autoAxis,
      subjectiveSph: subjectiveSph ?? this.subjectiveSph,
      subjectiveCyl: subjectiveCyl ?? this.subjectiveCyl,
      subjectiveAxis: subjectiveAxis ?? this.subjectiveAxis,
      add: add ?? this.add,
    );
  }
}

class EyeExaminationWidget extends StatelessWidget {
  final EyeData odData;
  final EyeData osData;
  final Function(EyeData) onOdChanged;
  final Function(EyeData) onOsChanged;

  const EyeExaminationWidget({
    super.key,
    required this.odData,
    required this.osData,
    required this.onOdChanged,
    required this.onOsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildEyePanel(odData, onOdChanged, AppColors.odColor, 'OD', 'العين اليمنى (OD)')),
        const SizedBox(width: 16),
        Expanded(child: _buildEyePanel(osData, onOsChanged, AppColors.osColor, 'OS', 'العين اليسرى (OS)')),
      ],
    );
  }

  Widget _buildEyePanel(EyeData data, Function(EyeData) onChanged, Color eyeColor, String label, String title) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(top: BorderSide(color: eyeColor, width: 4)),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(color: eyeColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _sectionHeader('بدون تصحيح', eyeColor),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: QuickVAButtons(selectedValue: data.ucvaFar, onValueSelected: (v) => onChanged(data.copyWith(ucvaFar: v)), label: 'بعيد')),
                        const SizedBox(width: 4),
                        Expanded(child: QuickVAButtons(selectedValue: data.ucvaNear, onValueSelected: (v) => onChanged(data.copyWith(ucvaNear: v)), label: 'قريب')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _sectionHeader('النظارة الحالية', eyeColor),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: QuickVAButtons(selectedValue: data.presentingVaFar, onValueSelected: (v) => onChanged(data.copyWith(presentingVaFar: v)), label: 'بعيد')),
                        const SizedBox(width: 4),
                        Expanded(child: QuickVAButtons(selectedValue: data.presentingVaNear, onValueSelected: (v) => onChanged(data.copyWith(presentingVaNear: v)), label: 'قريب')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    _sectionHeader('قراءة الكمبيوتر', eyeColor),
                    const SizedBox(height: 8),
                    _buildRefractionRow(
                      sphVal: data.autoSph,
                      cylVal: data.autoCyl,
                      axisVal: data.autoAxis?.toInt(),
                      onSphChanged: (v) => onChanged(data.copyWith(autoSph: v)),
                      onCylChanged: (v) => onChanged(data.copyWith(autoCyl: v)),
                      onAxisChanged: (v) => onChanged(data.copyWith(autoAxis: v?.toDouble())),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    _sectionHeader('الوصفة المعتمدة', eyeColor),
                    const SizedBox(height: 8),
                    _buildRefractionRow(
                      sphVal: data.subjectiveSph,
                      cylVal: data.subjectiveCyl,
                      axisVal: data.subjectiveAxis?.toInt(),
                      onSphChanged: (v) => onChanged(data.copyWith(subjectiveSph: v)),
                      onCylChanged: (v) => onChanged(data.copyWith(subjectiveCyl: v)),
                      onAxisChanged: (v) => onChanged(data.copyWith(subjectiveAxis: v?.toDouble())),
                    ),
                    const SizedBox(height: 8),
                    QuickSelectButtons<double>(
                      values: ExaminationConstants.addValues,
                      selectedValue: data.add,
                      onValueSelected: (v) => onChanged(data.copyWith(add: v)),
                      label: 'Add',
                      displayFunction: (v) => v == 0.0 ? '0' : '+${v.toStringAsFixed(2)}',
                      selectedColor: eyeColor,
                      buttonHeight: 28,
                      buttonMinWidth: 40,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRefractionRow({
    required double? sphVal,
    required double? cylVal,
    required int? axisVal,
    required Function(double?) onSphChanged,
    required Function(double?) onCylChanged,
    required Function(int?) onAxisChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: QuickSelectButtons<double>(
            values: ExaminationConstants.sphCommonValues,
            selectedValue: sphVal,
            onValueSelected: onSphChanged,
            label: 'Sph',
            displayFunction: ExaminationConstants.formatSphCyl,
            buttonHeight: 28,
            buttonMinWidth: 45,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: QuickSelectButtons<double>(
            values: ExaminationConstants.cylValues,
            selectedValue: cylVal,
            onValueSelected: onCylChanged,
            label: 'Cyl',
            displayFunction: (v) => v == 0.0 ? '0' : v.toStringAsFixed(2),
            buttonHeight: 28,
            buttonMinWidth: 40,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: QuickSelectButtons<int>(
            values: ExaminationConstants.axisValues,
            selectedValue: axisVal,
            onValueSelected: onAxisChanged,
            label: 'Axis',
            displayFunction: (v) => '$v°',
            buttonHeight: 28,
            buttonMinWidth: 38,
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
