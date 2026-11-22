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
  double? nearCyl;
  double? nearAxis;
  // حقول مستقلة لشلل المطابقة والـ ADD في قراءة الكمبيوتر
  double? cycloSph;
  double? cycloCyl;
  double? cycloAxis;
  double? autoAdd;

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
    this.nearCyl,
    this.nearAxis,
    this.cycloSph,
    this.cycloCyl,
    this.cycloAxis,
    this.autoAdd,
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
    double? nearCyl,
    double? nearAxis,
    double? cycloSph,
    double? cycloCyl,
    double? cycloAxis,
    double? autoAdd,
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
      nearCyl: nearCyl ?? this.nearCyl,
      nearAxis: nearAxis ?? this.nearAxis,
      cycloSph: cycloSph ?? this.cycloSph,
      cycloCyl: cycloCyl ?? this.cycloCyl,
      cycloAxis: cycloAxis ?? this.cycloAxis,
      autoAdd: autoAdd ?? this.autoAdd,
    );
  }
}

enum EyeExamPart { acuity, glasses, computer }

class EyeExaminationWidget extends StatefulWidget {
  final EyeData odData;
  final EyeData osData;
  final Function(EyeData) onOdChanged;
  final Function(EyeData) onOsChanged;
  final EyeExamPart? part;

  const EyeExaminationWidget({
    super.key,
    required this.odData,
    required this.osData,
    required this.onOdChanged,
    required this.onOsChanged,
    this.part,
  });

  @override
  State<EyeExaminationWidget> createState() => _EyeExaminationWidgetState();
}

class _EyeExaminationWidgetState extends State<EyeExaminationWidget> {
  int _manualNonce = 0;

  static const double _manualDouble = 100000;
  static const String _manualString = '__manual__';

  void _dropFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final part = widget.part;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (part == null || part == EyeExamPart.acuity) ...[
          if (part == null) ...[
            _sectionTitle('القدرة البصرية (Visual Acuity)',
                Icons.visibility_outlined, AppColors.primary),
            const SizedBox(height: 10),
          ],
          _buildVATable(),
          if (part == null) const SizedBox(height: 20),
        ],
        if (part == null || part == EyeExamPart.glasses) ...[
          if (part == null) ...[
            _sectionTitle('وصفة النظارة (Glasses Prescription)',
                Icons.remove_red_eye_outlined, AppColors.odColor),
            const SizedBox(height: 10),
          ],
          _buildGlassesPrescriptionTable(),
          if (part == null) const SizedBox(height: 20),
        ],
        if (part == null || part == EyeExamPart.computer) ...[
          if (part == null) ...[
            _sectionTitle('قراءة الكمبيوتر (Autorefractor)',
                Icons.computer_outlined, AppColors.osColor),
            const SizedBox(height: 10),
          ],
          _buildAutorefractorTable(),
        ],
      ],
    );
  }

  Widget _sectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2)),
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
              boxShadow: const [
                BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 3,
                    offset: Offset(0, 1))
              ],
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
                  onOdChanged: (v) =>
                      widget.onOdChanged(widget.odData.copyWith(ucvaFar: v)),
                  onOsChanged: (v) =>
                      widget.onOsChanged(widget.osData.copyWith(ucvaFar: v)),
                  isEven: false,
                ),
                // بنظارة - بعيد
                _vaTableRow(
                  label: 'بنظارة',
                  odValue: widget.odData.presentingVaFar,
                  osValue: widget.osData.presentingVaFar,
                  onOdChanged: (v) => widget
                      .onOdChanged(widget.odData.copyWith(presentingVaFar: v)),
                  onOsChanged: (v) => widget
                      .onOsChanged(widget.osData.copyWith(presentingVaFar: v)),
                  isEven: true,
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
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
        ? const BorderRadius.only(
            bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10))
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                alignment: Alignment.centerRight,
                child: Text(label,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    )),
              ),
            ),
            // OD dropdown
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(
                      right: BorderSide(color: AppColors.borderLight),
                      left: BorderSide(color: AppColors.borderLight)),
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

  Widget _vaDropdown(
      String? value, Function(String?) onChanged, Color accentColor) {
    final options = <String>[...ExaminationConstants.vaValues];
    if (value != null && value.isNotEmpty && !options.contains(value)) {
      options.add(value);
    }
    return DropdownButtonFormField<String>(
      key: ValueKey('va-$_manualNonce'),
      value: value,
      onTap: _dropFocus,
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
      hint: const Text('اختر',
          style: TextStyle(
              fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight)),
      style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 13,
          color: accentColor,
          fontWeight: FontWeight.w600),
      items: [
        DropdownMenuItem<String>(
          value: _manualString,
          child: Text('إدخال يدوي',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ),
        const DropdownMenuItem<String>(
            value: null,
            child: Text('—',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textLight))),
        ...options.map((v) => DropdownMenuItem<String>(
              value: v,
              child: Text(v,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
            )),
      ],
      onChanged: (v) async {
        if (v == _manualString) {
          setState(() => _manualNonce++);
          final typed = await _askManualText('القدرة البصرية');
          if (typed != null) onChanged(typed);
          _dropFocus();
          return;
        }
        onChanged(v);
        _dropFocus();
      },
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
              boxShadow: const [
                BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 3,
                    offset: Offset(0, 1))
              ],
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
                    ],
                  ),
                ),
                // Distance OD
                _glassesPrescRow(
                  cat: 'Distance',
                  eye: 'OD',
                  catColor: AppColors.odColor,
                  sphValue: widget.odData.subjectiveSph,
                  cylValue: widget.odData.subjectiveCyl,
                  axisValue: widget.odData.subjectiveAxis?.toInt(),
                  onSphChanged: (v) => widget
                      .onOdChanged(widget.odData.copyWith(subjectiveSph: v)),
                  onCylChanged: (v) => widget
                      .onOdChanged(widget.odData.copyWith(subjectiveCyl: v)),
                  onAxisChanged: (v) => widget.onOdChanged(
                      widget.odData.copyWith(subjectiveAxis: v?.toDouble())),
                  showCatLabel: true,
                  isEven: false,
                ),
                // Distance OS
                _glassesPrescRow(
                  cat: 'Distance',
                  eye: 'OS',
                  catColor: AppColors.osColor,
                  sphValue: widget.osData.subjectiveSph,
                  cylValue: widget.osData.subjectiveCyl,
                  axisValue: widget.osData.subjectiveAxis?.toInt(),
                  onSphChanged: (v) => widget
                      .onOsChanged(widget.osData.copyWith(subjectiveSph: v)),
                  onCylChanged: (v) => widget
                      .onOsChanged(widget.osData.copyWith(subjectiveCyl: v)),
                  onAxisChanged: (v) => widget.onOsChanged(
                      widget.osData.copyWith(subjectiveAxis: v?.toDouble())),
                  showCatLabel: false,
                  isEven: true,
                ),
                // Divider
                const Divider(height: 1, color: AppColors.border),
                // Near OD
                _glassesPrescRow(
                  cat: 'Near',
                  eye: 'OD',
                  catColor: AppColors.odColor,
                  sphValue: null,
                  cylValue: widget.odData.nearCyl,
                  axisValue: widget.odData.nearAxis?.toInt(),
                  onSphChanged: (_) {},
                  onCylChanged: (v) =>
                      widget.onOdChanged(widget.odData.copyWith(nearCyl: v)),
                  onAxisChanged: (v) => widget.onOdChanged(
                      widget.odData.copyWith(nearAxis: v?.toDouble())),
                  showCatLabel: true,
                  isEven: false,
                  useNearFields: true,
                  nearSphValue: widget.odData.add,
                  onNearSphChanged: (v) =>
                      widget.onOdChanged(widget.odData.copyWith(add: v)),
                ),
                // Near OS
                _glassesPrescRow(
                  cat: 'Near',
                  eye: 'OS',
                  catColor: AppColors.osColor,
                  sphValue: null,
                  cylValue: widget.osData.nearCyl,
                  axisValue: widget.osData.nearAxis?.toInt(),
                  onSphChanged: (_) {},
                  onCylChanged: (v) =>
                      widget.onOsChanged(widget.osData.copyWith(nearCyl: v)),
                  onAxisChanged: (v) => widget.onOsChanged(
                      widget.osData.copyWith(nearAxis: v?.toDouble())),
                  showCatLabel: false,
                  isEven: true,
                  isLast: true,
                  useNearFields: true,
                  nearSphValue: widget.osData.add,
                  onNearSphChanged: (v) =>
                      widget.onOsChanged(widget.osData.copyWith(add: v)),
                ),
              ],
            ),
          ),
        ),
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
        ? const BorderRadius.only(
            bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10))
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
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                alignment: Alignment.center,
                child: showCatLabel
                    ? Text(cat,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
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
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                alignment: Alignment.center,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: catColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(eye,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: catColor,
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
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: useNearFields
                    ? _addDropdown(
                        nearSphValue, onNearSphChanged ?? (_) {}, catColor)
                    : _sphDropdown(sphValue, onSphChanged, catColor),
              ),
            ),
            // CYL
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: _cylDropdown(cylValue, onCylChanged, catColor),
              ),
            ),
            // AXIS
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: _AxisField(
                  value: axisValue,
                  accentColor: catColor,
                  onChanged: onAxisChanged,
                ),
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
              boxShadow: const [
                BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 3,
                    offset: Offset(0, 1))
              ],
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
                  label: 'OD',
                  labelColor: AppColors.odColor,
                  sphValue: widget.odData.autoSph,
                  cylValue: widget.odData.autoCyl,
                  axisValue: widget.odData.autoAxis?.toInt(),
                  onSphChanged: (v) =>
                      widget.onOdChanged(widget.odData.copyWith(autoSph: v)),
                  onCylChanged: (v) =>
                      widget.onOdChanged(widget.odData.copyWith(autoCyl: v)),
                  onAxisChanged: (v) => widget.onOdChanged(
                      widget.odData.copyWith(autoAxis: v?.toDouble())),
                  isEven: false,
                ),
                // OS قبل
                _autoRefRow(
                  label: 'OS',
                  labelColor: AppColors.osColor,
                  sphValue: widget.osData.autoSph,
                  cylValue: widget.osData.autoCyl,
                  axisValue: widget.osData.autoAxis?.toInt(),
                  onSphChanged: (v) =>
                      widget.onOsChanged(widget.osData.copyWith(autoSph: v)),
                  onCylChanged: (v) =>
                      widget.onOsChanged(widget.osData.copyWith(autoCyl: v)),
                  onAxisChanged: (v) => widget.onOsChanged(
                      widget.osData.copyWith(autoAxis: v?.toDouble())),
                  isEven: true,
                ),
                const Divider(height: 1, color: AppColors.border),
                // OD بعد شلل المطابقة
                _autoRefRow(
                  label: 'OD بعد شلل المطابقة',
                  labelColor: AppColors.odColor,
                  sphValue: widget.odData.cycloSph,
                  cylValue: widget.odData.cycloCyl,
                  axisValue: widget.odData.cycloAxis?.toInt(),
                  onSphChanged: (v) =>
                      widget.onOdChanged(widget.odData.copyWith(cycloSph: v)),
                  onCylChanged: (v) =>
                      widget.onOdChanged(widget.odData.copyWith(cycloCyl: v)),
                  onAxisChanged: (v) => widget.onOdChanged(
                      widget.odData.copyWith(cycloAxis: v?.toDouble())),
                  isEven: false,
                ),
                // OS بعد شلل المطابقة
                _autoRefRow(
                  label: 'OS بعد شلل المطابقة',
                  labelColor: AppColors.osColor,
                  sphValue: widget.osData.cycloSph,
                  cylValue: widget.osData.cycloCyl,
                  axisValue: widget.osData.cycloAxis?.toInt(),
                  onSphChanged: (v) =>
                      widget.onOsChanged(widget.osData.copyWith(cycloSph: v)),
                  onCylChanged: (v) =>
                      widget.onOsChanged(widget.osData.copyWith(cycloCyl: v)),
                  onAxisChanged: (v) => widget.onOsChanged(
                      widget.osData.copyWith(cycloAxis: v?.toDouble())),
                  isEven: true,
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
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
        ? const BorderRadius.only(
            bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10))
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: const BoxDecoration(
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                alignment: Alignment.centerRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: labelColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(label,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: labelColor,
                      )),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: _sphDropdown(sphValue, onSphChanged, labelColor),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: const BoxDecoration(
                  border:
                      Border(left: BorderSide(color: AppColors.borderLight)),
                ),
                child: _cylDropdown(cylValue, onCylChanged, labelColor),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: _AxisField(
                  value: axisValue,
                  accentColor: labelColor,
                  onChanged: onAxisChanged,
                ),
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

  Widget _sphDropdown(
      double? value, Function(double?) onChanged, Color accentColor) {
    return _doubleDropdown(
      value: value,
      presets: ExaminationConstants.sphCommonValues,
      onChanged: onChanged,
      accentColor: accentColor,
      title: 'الكرة (SPH)',
      format: ExaminationConstants.formatSphCyl,
      min: -30,
      max: 30,
    );
  }

  Widget _cylDropdown(
      double? value, Function(double?) onChanged, Color accentColor) {
    return _doubleDropdown(
      value: value,
      presets: ExaminationConstants.cylValues,
      onChanged: onChanged,
      accentColor: accentColor,
      title: 'الانحراف (CYL)',
      format: (v) => v == 0 ? '0' : v.toStringAsFixed(2),
      min: -20,
      max: 20,
    );
  }

  Widget _doubleDropdown({
    required double? value,
    required List<double> presets,
    required Function(double?) onChanged,
    required Color accentColor,
    required String title,
    required String Function(double) format,
    required double min,
    required double max,
  }) {
    double? selected = value;
    final options = <double>[...presets];
    if (value != null) {
      double? match;
      for (final preset in presets) {
        if ((preset - value).abs() < 0.001) {
          match = preset;
          break;
        }
      }
      selected = match ?? value;
      if (match == null) options.add(value);
    }
    return DropdownButtonFormField<double>(
      key: ValueKey('$title-$_manualNonce'),
      value: selected,
      onTap: _dropFocus,
      isExpanded: true,
      decoration: _dropdownDecoration(accentColor, selected != null),
      hint: _dropdownHint(),
      style: _dropdownStyle(accentColor),
      items: [
        DropdownMenuItem<double>(
          value: _manualDouble,
          child: Text('إدخال يدوي',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ),
        const DropdownMenuItem<double>(
            value: null,
            child: Text('—',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textLight))),
        ...options.map((v) => DropdownMenuItem<double>(
              value: v,
              child: Text(format(v),
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
            )),
      ],
      onChanged: (v) async {
        if (v == _manualDouble) {
          setState(() => _manualNonce++);
          final typed = await _askManualDouble(title, min: min, max: max);
          if (typed != null) onChanged(typed);
          _dropFocus();
          return;
        }
        onChanged(v);
        _dropFocus();
      },
    );
  }

  Future<double?> _askManualDouble(String title,
      {required double min, required double max}) {
    final ctrl = TextEditingController();
    String? error;
    return showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(title,
              style: const TextStyle(
                  fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(
                decimal: true, signed: true),
            style: const TextStyle(fontFamily: 'Cairo'),
            decoration: InputDecoration(
              hintText: 'مثال: 15 أو 16 أو -7.25',
              hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
              errorText: error,
            ),
            onSubmitted: (_) => _submitManualDouble(ctx, ctrl, setLocal, min, max,
                (message) => error = message),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            TextButton(
              onPressed: () => _submitManualDouble(ctx, ctrl, setLocal, min, max,
                  (message) => error = message),
              child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo')),
            ),
          ],
        ),
      ),
    );
  }

  void _submitManualDouble(
    BuildContext ctx,
    TextEditingController ctrl,
    void Function(void Function()) setLocal,
    double min,
    double max,
    void Function(String?) setError,
  ) {
    final raw = ctrl.text.trim().replaceAll(',', '.').replaceAll('+', '');
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed < min || parsed > max) {
      setLocal(() => setError('أدخل رقماً بين $min و $max'));
      return;
    }
    final rounded = (parsed * 100).round() / 100;
    Navigator.pop(ctx, rounded);
  }

  Widget _addDropdown(
      double? value, Function(double?) onChanged, Color accentColor) {
    return _doubleDropdown(
      value: value,
      presets: ExaminationConstants.addValues,
      onChanged: onChanged,
      accentColor: accentColor,
      title: 'الإضافة (ADD)',
      format: (v) => v == 0
          ? '0'
          : (v > 0 ? '+${v.toStringAsFixed(2)}' : v.toStringAsFixed(2)),
      min: 0,
      max: 15,
    );
  }

  Future<String?> _askManualText(String title) {
    final ctrl = TextEditingController();
    String? error;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(title,
              style: const TextStyle(
                  fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            style: const TextStyle(fontFamily: 'Cairo'),
            decoration: InputDecoration(
              hintText: 'مثال: 0.15 أو 6/9 أو CF',
              hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
              errorText: error,
            ),
            onSubmitted: (_) {
              final text = ctrl.text.trim();
              if (text.isEmpty) {
                setLocal(() => error = 'أدخل قيمة');
                return;
              }
              Navigator.pop(ctx, text);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            TextButton(
              onPressed: () {
                final text = ctrl.text.trim();
                if (text.isEmpty) {
                  setLocal(() => error = 'أدخل قيمة');
                  return;
                }
                Navigator.pop(ctx, text);
              },
              child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo')),
            ),
          ],
        ),
      ),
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
        borderSide: BorderSide(
            color: hasValue ? accentColor.withOpacity(0.5) : AppColors.border),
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
    return TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13,
        color: accentColor,
        fontWeight: FontWeight.w600);
  }

  Widget _dropdownHint() {
    return const Text('—',
        style: TextStyle(
            fontFamily: 'Cairo', fontSize: 12, color: AppColors.textLight));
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

class _AxisField extends StatefulWidget {
  final int? value;
  final Color accentColor;
  final ValueChanged<int?> onChanged;

  const _AxisField({
    required this.value,
    required this.accentColor,
    required this.onChanged,
  });

  @override
  State<_AxisField> createState() => _AxisFieldState();
}

class _AxisFieldState extends State<_AxisField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value?.toString() ?? '');
  }

  @override
  void didUpdateWidget(_AxisField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.value?.toString() ?? '';
    if (widget.value != oldWidget.value && _ctrl.text != next) {
      _ctrl.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _commit(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    final parsed = int.tryParse(text);
    if (parsed == null || parsed < 0 || parsed > 180) return;
    if (parsed != widget.value) widget.onChanged(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = _ctrl.text.trim().isNotEmpty;
    return TextField(
      controller: _ctrl,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13,
        color: widget.accentColor,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: '0-180',
        hintStyle: const TextStyle(
            fontFamily: 'Cairo', fontSize: 11, color: AppColors.textLight),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        filled: true,
        fillColor:
            hasValue ? widget.accentColor.withOpacity(0.06) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: widget.accentColor.withOpacity(0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(
              color: hasValue
                  ? widget.accentColor.withOpacity(0.5)
                  : AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: widget.accentColor, width: 1.5),
        ),
      ),
      onChanged: _commit,
    );
  }
}
