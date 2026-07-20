import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/examination_constants.dart';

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

class EyeExaminationWidget extends StatefulWidget {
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
  State<EyeExaminationWidget> createState() => _EyeExaminationWidgetState();
}

class _EyeExaminationWidgetState extends State<EyeExaminationWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ────── قسم 1: القدرة البصرية ──────
        _sectionTitle('القدرة البصرية (Visual Acuity)', Icons.visibility_outlined, AppColors.primary),
        const SizedBox(height: 10),
        _buildVATable(),
        const SizedBox(height: 20),

        // ────── قسم 2: وصفة النظارة ──────
        _sectionTitle('وصفة النظارة (Glasses Prescription)', Icons.remove_red_eye_outlined, AppColors.odColor),
        const SizedBox(height: 10),
        _buildGlassesPrescriptionTable(),
        const SizedBox(height: 20),

        // ────── قسم 3: قراءة الكمبيوتر ──────
        _sectionTitle('قراءة الكمبيوتر (Autorefractor)', Icons.computer_outlined, AppColors.osColor),
        const SizedBox(height: 10),
        _buildAutorefractorTable(),
      ],
    );
  }

  Widget _sectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 4, height: 20,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Text(title,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            )),
      ],
    );
  }

  // ══════════════════════════════════════════
  // جدول القدرة البصرية
  // ══════════════════════════════════════════
  Widget _buildVATable() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
              boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 3, offset: Offset(0, 1))],
            ),
            child: Column(
              children: [
                // رأس الجدول
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryVeryLight,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  child: Row(
                    children: [
                      _tableHeaderCell('', flex: 4),
                      _tableHeaderCell('OD', flex: 3, color: AppColors.odColor),
                      _tableHeaderCell('OS', flex: 3, color: AppColors.osColor),
                    ],
                  ),
                ),
                // بدون تصحيح - بعيد
                _vaTableRow(
                  label: 'بدون تصحيح',
                  odValue: widget.odData.ucvaFar,
                  osValue: widget.osData.ucvaFar,
                  onOdChanged: (v) => widget.onOdChanged(widget.odData.copyWith(ucvaFar: v)),
                  onOsChanged: (v) => widget.onOsChanged(widget.osData.copyWith(ucvaFar: v)),
                  isEven: false,
                ),
                // بنظارة - بعيد
                _vaTableRow(
                  label: 'بنظارة',
                  odValue: widget.odData.presentingVaFar,
                  osValue: widget.osData.presentingVaFar,
                  onOdChanged: (v) => widget.onOdChanged(widget.odData.copyWith(presentingVaFar: v)),
                  onOsChanged: (v) => widget.onOsChanged(widget.osData.copyWith(presentingVaFar: v)),
                  isEven: true,
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 0), // reserve space - table is left-aligned
        const Expanded(flex: 2, child: SizedBox()), // spacer to make table narrower
      ],
    );
  }

  Widget _vaTableRow({
    required String label,
    required String? odValue,
    required String? osValue,
    required Function(String?) onOdChanged,
    required Function(String?) onOsChanged,
    required bool isEven,
    bool isLast = false,
  }) {
    final bg = isEven ? const Color(0xFFF8FAFC) : Colors.white;
    final borderRadius = isLast
        ? const BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10))
        : BorderRadius.zero;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: borderRadius,
        border: const Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Label
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                alignment: Alignment.centerRight,
                child: Text(label,
                    style: const TextStyle(
                      fontFamily: 'Cairo', fontSize: 12,
                      fontWeight: FontWeight.w600, color: AppColors.textSecondary,
                    )),
              ),
            ),
            // OD dropdown
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: AppColors.borderLight), left: BorderSide(color: AppColors.borderLight)),
                ),
                child: _vaDropdown(odValue, onOdChanged, AppColors.odColor),
              ),
            ),
            // OS dropdown
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: _vaDropdown(osValue, onOsChanged, AppColors.osColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vaDropdown(String? value, Function(String?) onChanged, Color accentColor) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: accentColor.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: accentColor, width: 1.5),
        ),
        filled: true,
        fillColor: value != null ? accentColor.withOpacity(0.05) : Colors.white,
        isDense: true,
      ),
      hint: const Text('اختر', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight)),
      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: accentColor, fontWeight: FontWeight.w600),
      items: [
        const DropdownMenuItem<String>(value: null, child: Text('—', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight))),
        ...ExaminationConstants.vaValues.map((v) => DropdownMenuItem<String>(
          value: v,
          child: Text(v, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
        )),
      ],
      onChanged: onChanged,
    );
  }

  // ══════════════════════════════════════════
  // جدول وصفة النظارة
  // ══════════════════════════════════════════
  Widget _buildGlassesPrescriptionTable() {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        children: [
          // رأس الجدول
          Container(
            decoration: BoxDecoration(
              color: AppColors.primaryVeryLight,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                _tableHeaderCell('', flex: 2),
                _tableHeaderCell('', flex: 2),
                _tableHeaderCell('SPH', flex: 3),
                _tableHeaderCell('CYL', flex: 3),
                _tableHeaderCell('AXIS', flex: 3),
                _tableHeaderCell('PD', flex: 2),
              ],
            ),
          ),
          // Distance OD
          _glassesPrescRow(
            cat: 'Distance', eye: 'OD',
            catColor: AppColors.odColor,
            sphValue: widget.odData.subjectiveSph,
            cylValue: widget.odData.subjectiveCyl,
            axisValue: widget.odData.subjectiveAxis?.toInt(),
            onSphChanged: (v) => widget.onOdChanged(widget.odData.copyWith(subjectiveSph: v)),
            onCylChanged: (v) => widget.onOdChanged(widget.odData.copyWith(subjectiveCyl: v)),
            onAxisChanged: (v) => widget.onOdChanged(widget.odData.copyWith(subjectiveAxis: v?.toDouble())),
            showCatLabel: true, isEven: false,
          ),
          // Distance OS
          _glassesPrescRow(
            cat: 'Distance', eye: 'OS',
            catColor: AppColors.osColor,
            sphValue: widget.osData.subjectiveSph,
            cylValue: widget.osData.subjectiveCyl,
            axisValue: widget.osData.subjectiveAxis?.toInt(),
            onSphChanged: (v) => widget.onOsChanged(widget.osData.copyWith(subjectiveSph: v)),
            onCylChanged: (v) => widget.onOsChanged(widget.osData.copyWith(subjectiveCyl: v)),
            onAxisChanged: (v) => widget.onOsChanged(widget.osData.copyWith(subjectiveAxis: v?.toDouble())),
            showCatLabel: false, isEven: true,
          ),
          // Divider
          const Divider(height: 1, color: AppColors.border),
          // Near OD
          _glassesPrescRow(
            cat: 'Near', eye: 'OD',
            catColor: AppColors.odColor,
            sphValue: null,
            cylValue: null,
            axisValue: null,
            onSphChanged: (_) {},
            onCylChanged: (_) {},
            onAxisChanged: (_) {},
            showCatLabel: true, isEven: false,
            useNearFields: true,
            nearSphValue: widget.odData.add,
            onNearSphChanged: (v) => widget.onOdChanged(widget.odData.copyWith(add: v)),
          ),
          // Near OS
          _glassesPrescRow(
            cat: 'Near', eye: 'OS',
            catColor: AppColors.osColor,
            sphValue: null,
            cylValue: null,
            axisValue: null,
            onSphChanged: (_) {},
            onCylChanged: (_) {},
            onAxisChanged: (_) {},
            showCatLabel: false, isEven: true, isLast: true,
            useNearFields: true,
            nearSphValue: widget.osData.add,
            onNearSphChanged: (v) => widget.onOsChanged(widget.osData.copyWith(add: v)),
          ),
        ],
      ),
          ),
        ),
        const Expanded(flex: 1, child: SizedBox()),
      ],
    );
  }

  Widget _glassesPrescRow({
    required String cat,
    required String eye,
    required Color catColor,
    required double? sphValue,
    required double? cylValue,
    required int? axisValue,
    required Function(double?) onSphChanged,
    required Function(double?) onCylChanged,
    required Function(int?) onAxisChanged,
    required bool showCatLabel,
    required bool isEven,
    bool isLast = false,
    bool useNearFields = false,
    double? nearSphValue,
    Function(double?)? onNearSphChanged,
  }) {
    final bg = isEven ? const Color(0xFFF8FAFC) : Colors.white;
    final borderRadius = isLast
        ? const BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10))
        : BorderRadius.zero;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: borderRadius,
        border: const Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // فئة (Distance/Near)
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                alignment: Alignment.center,
                child: showCatLabel
                    ? Text(cat,
                        style: TextStyle(
                          fontFamily: 'Cairo', fontSize: 12,
                          fontWeight: FontWeight.w700, color: AppColors.textPrimary,
                        ))
                    : const SizedBox.shrink(),
              ),
            ),
            // العين
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: catColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(eye,
                      style: TextStyle(
                        fontFamily: 'Cairo', fontSize: 12,
                        fontWeight: FontWeight.w700, color: catColor,
                      )),
                ),
              ),
            ),
            // SPH
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: useNearFields
                    ? _addDropdown(nearSphValue, onNearSphChanged ?? (_) {}, catColor)
                    : _sphDropdown(sphValue, onSphChanged, catColor),
              ),
            ),
            // CYL
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: useNearFields
                    ? _emptyCell()
                    : _cylDropdown(cylValue, onCylChanged, catColor),
              ),
            ),
            // AXIS
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: useNearFields
                    ? _emptyCell()
                    : _axisDropdown(axisValue, onAxisChanged, catColor),
              ),
            ),
            // PD (placeholder for future)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: _emptyCell(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════
  // جدول قراءة الكمبيوتر (قبل / بعد / ADD)
  // ══════════════════════════════════════════
  Widget _buildAutorefractorTable() {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        children: [
          // رأس الجدول
          Container(
            decoration: BoxDecoration(
              color: AppColors.primaryVeryLight,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                _tableHeaderCell('', flex: 3),
                _tableHeaderCell('SPH', flex: 3),
                _tableHeaderCell('CYL', flex: 3),
                _tableHeaderCell('AXIS', flex: 3),
              ],
            ),
          ),
          // OD قبل
          _autoRefRow(
            label: 'OD - قبل',
            labelColor: AppColors.odColor,
            sphValue: widget.odData.autoSph,
            cylValue: widget.odData.autoCyl,
            axisValue: widget.odData.autoAxis?.toInt(),
            onSphChanged: (v) => widget.onOdChanged(widget.odData.copyWith(autoSph: v)),
            onCylChanged: (v) => widget.onOdChanged(widget.odData.copyWith(autoCyl: v)),
            onAxisChanged: (v) => widget.onOdChanged(widget.odData.copyWith(autoAxis: v?.toDouble())),
            isEven: false,
          ),
          // OS قبل
          _autoRefRow(
            label: 'OS - قبل',
            labelColor: AppColors.osColor,
            sphValue: widget.osData.autoSph,
            cylValue: widget.osData.autoCyl,
            axisValue: widget.osData.autoAxis?.toInt(),
            onSphChanged: (v) => widget.onOsChanged(widget.osData.copyWith(autoSph: v)),
            onCylChanged: (v) => widget.onOsChanged(widget.osData.copyWith(autoCyl: v)),
            onAxisChanged: (v) => widget.onOsChanged(widget.osData.copyWith(autoAxis: v?.toDouble())),
            isEven: true,
          ),
          const Divider(height: 1, color: AppColors.border),
          // OD بعد
          _autoRefRow(
            label: 'OD - بعد',
            labelColor: AppColors.odColor,
            sphValue: widget.odData.subjectiveSph,
            cylValue: widget.odData.subjectiveCyl,
            axisValue: widget.odData.subjectiveAxis?.toInt(),
            onSphChanged: (v) => widget.onOdChanged(widget.odData.copyWith(subjectiveSph: v)),
            onCylChanged: (v) => widget.onOdChanged(widget.odData.copyWith(subjectiveCyl: v)),
            onAxisChanged: (v) => widget.onOdChanged(widget.odData.copyWith(subjectiveAxis: v?.toDouble())),
            isEven: false,
          ),
          // OS بعد
          _autoRefRow(
            label: 'OS - بعد',
            labelColor: AppColors.osColor,
            sphValue: widget.osData.subjectiveSph,
            cylValue: widget.osData.subjectiveCyl,
            axisValue: widget.osData.subjectiveAxis?.toInt(),
            onSphChanged: (v) => widget.onOsChanged(widget.osData.copyWith(subjectiveSph: v)),
            onCylChanged: (v) => widget.onOsChanged(widget.osData.copyWith(subjectiveCyl: v)),
            onAxisChanged: (v) => widget.onOsChanged(widget.osData.copyWith(subjectiveAxis: v?.toDouble())),
            isEven: true,
          ),
          const Divider(height: 1, color: AppColors.border),
          // ADD
          _autoRefAddRow(
            odAdd: widget.odData.add,
            osAdd: widget.osData.add,
            onOdAddChanged: (v) => widget.onOdChanged(widget.odData.copyWith(add: v)),
            onOsAddChanged: (v) => widget.onOsChanged(widget.osData.copyWith(add: v)),
          ),
        ],
      ),
          ),
        ),
        const Expanded(flex: 1, child: SizedBox()),
      ],
    );
  }

  Widget _autoRefRow({
    required String label,
    required Color labelColor,
    required double? sphValue,
    required double? cylValue,
    required int? axisValue,
    required Function(double?) onSphChanged,
    required Function(double?) onCylChanged,
    required Function(int?) onAxisChanged,
    required bool isEven,
    bool isLast = false,
  }) {
    final bg = isEven ? const Color(0xFFF8FAFC) : Colors.white;
    final borderRadius = isLast
        ? const BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10))
        : BorderRadius.zero;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: borderRadius,
        border: const Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: labelColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(label,
                      style: TextStyle(
                        fontFamily: 'Cairo', fontSize: 12,
                        fontWeight: FontWeight.w700, color: labelColor,
                      )),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: _sphDropdown(sphValue, onSphChanged, labelColor),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: _cylDropdown(cylValue, onCylChanged, labelColor),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: _axisDropdown(axisValue, onAxisChanged, labelColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _autoRefAddRow({
    required double? odAdd,
    required double? osAdd,
    required Function(double?) onOdAddChanged,
    required Function(double?) onOsAddChanged,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF0F7FF),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                alignment: Alignment.centerRight,
                child: Text('ADD',
                    style: TextStyle(
                      fontFamily: 'Cairo', fontSize: 13,
                      fontWeight: FontWeight.w700, color: AppColors.primary,
                    )),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('OD', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AppColors.odColor, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    _addDropdown(odAdd, onOdAddChanged, AppColors.odColor),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('OS', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AppColors.osColor, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    _addDropdown(osAdd, onOsAddChanged, AppColors.osColor),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: _emptyCell(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════
  // Dropdown helpers
  // ══════════════════════════════════════════

  Widget _sphDropdown(double? value, Function(double?) onChanged, Color accentColor) {
    return DropdownButtonFormField<double>(
      value: value,
      isExpanded: true,
      decoration: _dropdownDecoration(accentColor, value != null),
      hint: _dropdownHint(),
      style: _dropdownStyle(accentColor),
      items: [
        const DropdownMenuItem<double>(value: null, child: Text('—', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight))),
        ...ExaminationConstants.sphCommonValues.map((v) => DropdownMenuItem<double>(
          value: v,
          child: Text(ExaminationConstants.formatSphCyl(v),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
        )),
      ],
      onChanged: onChanged,
    );
  }

  Widget _cylDropdown(double? value, Function(double?) onChanged, Color accentColor) {
    return DropdownButtonFormField<double>(
      value: value,
      isExpanded: true,
      decoration: _dropdownDecoration(accentColor, value != null),
      hint: _dropdownHint(),
      style: _dropdownStyle(accentColor),
      items: [
        const DropdownMenuItem<double>(value: null, child: Text('—', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight))),
        ...ExaminationConstants.cylValues.map((v) => DropdownMenuItem<double>(
          value: v,
          child: Text(v == 0.0 ? '0' : v.toStringAsFixed(2),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
        )),
      ],
      onChanged: onChanged,
    );
  }

  Widget _axisDropdown(int? value, Function(int?) onChanged, Color accentColor) {
    return DropdownButtonFormField<int>(
      value: value,
      isExpanded: true,
      decoration: _dropdownDecoration(accentColor, value != null),
      hint: _dropdownHint(),
      style: _dropdownStyle(accentColor),
      items: [
        const DropdownMenuItem<int>(value: null, child: Text('—', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight))),
        ...ExaminationConstants.axisValues.map((v) => DropdownMenuItem<int>(
          value: v,
          child: Text('${v}°', style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
        )),
      ],
      onChanged: onChanged,
    );
  }

  Widget _addDropdown(double? value, Function(double?) onChanged, Color accentColor) {
    return DropdownButtonFormField<double>(
      value: value,
      isExpanded: true,
      decoration: _dropdownDecoration(accentColor, value != null),
      hint: _dropdownHint(),
      style: _dropdownStyle(accentColor),
      items: [
        const DropdownMenuItem<double>(value: null, child: Text('—', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight))),
        ...ExaminationConstants.addValues.map((v) => DropdownMenuItem<double>(
          value: v,
          child: Text(v == 0.0 ? '0' : '+${v.toStringAsFixed(2)}',
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
        )),
      ],
      onChanged: onChanged,
    );
  }

  InputDecoration _dropdownDecoration(Color accentColor, bool hasValue) {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: accentColor.withOpacity(0.4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: hasValue ? accentColor.withOpacity(0.5) : AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: accentColor, width: 1.5),
      ),
      filled: true,
      fillColor: hasValue ? accentColor.withOpacity(0.06) : Colors.white,
      isDense: true,
    );
  }

  TextStyle _dropdownStyle(Color accentColor) {
    return TextStyle(fontFamily: 'Cairo', fontSize: 13, color: accentColor, fontWeight: FontWeight.w600);
  }

  Widget _dropdownHint() {
    return const Text('—', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight));
  }

  Widget _emptyCell() {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.borderLight),
      ),
      alignment: Alignment.center,
      child: const Text('—', style: TextStyle(color: AppColors.textLight, fontSize: 14)),
    );
  }

  // ══════════════════════════════════════════
  // Table header helpers
  // ══════════════════════════════════════════

  Widget _tableHeaderCell(String text, {int flex = 1, Color? color}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
