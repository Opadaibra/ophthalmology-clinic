import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../data/repositories/options_repository.dart';
import 'custom_tags_input.dart';

class FindingRowDef {
  final String label;
  final String category;
  final String odField;
  final String osField;

  const FindingRowDef(this.label, this.category, this.odField, this.osField);
}

const List<FindingRowDef> specializedFindingRows = [
  FindingRowDef('الأجفان', 'eyelids', 'eyelidsOd', 'eyelidsOs'),
  FindingRowDef('ملتحمة القرنية', 'conjunctiva', 'conjunctivaOd', 'conjunctivaOs'),
  FindingRowDef('البيت الأمامي', 'anterior_chamber', 'anteriorChamberOd', 'anteriorChamberOs'),
  FindingRowDef('العدسة', 'lens', 'lensOd', 'lensOs'),
  FindingRowDef('الجسم الزجاجي', 'vitreous', 'vitreousOd', 'vitreousOs'),
  FindingRowDef('الشبكية', 'retina_exam', 'retinaExamOd', 'retinaExamOs'),
  FindingRowDef('العصب البصري', 'optic_nerve', 'opticNerveOd', 'opticNerveOs'),
  FindingRowDef('C/D', 'cd_ratio', 'cdTextOd', 'cdTextOs'),
  FindingRowDef('ضغط العين', 'iop_finding', 'iopFindingOd', 'iopFindingOs'),
];

class SpecializedExamTable extends StatelessWidget {
  final Map<String, List<String>> findings;
  final void Function(String field, List<String> tags) onChanged;

  const SpecializedExamTable({
    super.key,
    required this.findings,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<OptionsRepository>(
      builder: (context, opts, _) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _header(),
              for (var i = 0; i < specializedFindingRows.length; i++)
                _row(context, opts, specializedFindingRows[i], i.isEven),
            ],
          ),
        );
      },
    );
  }

  Widget _header() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: const Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              'العين اليمنى',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            width: 132,
            child: Text(
              'الفحص',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.goldLight,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              'العين اليسرى',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, OptionsRepository opts, FindingRowDef def,
      bool even) {
    final suggestions = opts.getOptions(def.category);
    return Container(
      decoration: BoxDecoration(
        color: even ? const Color(0xFFF8F6F1) : Colors.white,
        border: const Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: CustomTagsInput(
              label: '',
              compact: true,
              initialTags: findings[def.odField] ?? const [],
              suggestions: suggestions,
              onTagsChanged: (tags) => onChanged(def.odField, tags),
              onAddSuggestion: (value) => opts.addOption(def.category, value),
              onDeleteSuggestion: (value) =>
                  opts.deleteOption(def.category, value),
            ),
          ),
          Container(
            width: 132,
            alignment: Alignment.center,
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              def.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: CustomTagsInput(
              label: '',
              compact: true,
              initialTags: findings[def.osField] ?? const [],
              suggestions: suggestions,
              onTagsChanged: (tags) => onChanged(def.osField, tags),
              onAddSuggestion: (value) => opts.addOption(def.category, value),
              onDeleteSuggestion: (value) =>
                  opts.deleteOption(def.category, value),
            ),
          ),
        ],
      ),
    );
  }
}
