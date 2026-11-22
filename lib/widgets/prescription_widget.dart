import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/examination_constants.dart';
import '../data/models/prescription_model.dart';
import '../data/repositories/options_repository.dart';

class PrescriptionWidget extends StatefulWidget {
  final List<PrescriptionModel> prescriptions;
  final Function(List<PrescriptionModel>) onChanged;

  const PrescriptionWidget({
    super.key,
    required this.prescriptions,
    required this.onChanged,
  });

  @override
  State<PrescriptionWidget> createState() => _PrescriptionWidgetState();
}

class _PrescriptionWidgetState extends State<PrescriptionWidget> {
  late List<PrescriptionModel> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.prescriptions);
  }

  @override
  void didUpdateWidget(PrescriptionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.prescriptions != widget.prescriptions) {
      _items = List.from(widget.prescriptions);
    }
  }

  void _emit() => widget.onChanged(List<PrescriptionModel>.from(_items));

  bool _matchesCategory(String? itemCategory, String category) {
    if (category.isEmpty) {
      return itemCategory == null ||
          itemCategory.isEmpty ||
          !ExaminationConstants.medicineCategories.contains(itemCategory);
    }
    return itemCategory == category;
  }

  bool _selected(String category, String name) {
    return _items.any(
        (p) => p.drugName == name && _matchesCategory(p.category, category));
  }

  void _toggle(String category, String name) {
    setState(() {
      if (_selected(category, name)) {
        _items.removeWhere(
            (p) => p.drugName == name && _matchesCategory(p.category, category));
      } else {
        _items.add(PrescriptionModel(
          drugName: name,
          category: category.isEmpty ? null : category,
        ));
      }
    });
    _emit();
  }

  Future<void> _deleteCatalogDrug(String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الدواء',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text('هل تريد حذف "$name" من الأدوية المحفوظة؟',
            style: const TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف',
                style: TextStyle(fontFamily: 'Cairo', color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _items.removeWhere((p) => p.drugName == name));
    _emit();
    await context.read<OptionsRepository>().deleteDrug(name);
  }

  Future<void> _addCatalogDrug(String category) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة دواء',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(fontFamily: 'Cairo'),
          decoration: const InputDecoration(
            hintText: 'اسم الدواء',
            hintStyle: TextStyle(fontFamily: 'Cairo'),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;
    await context.read<OptionsRepository>().addDrug(name, category: category);
    if (!_selected(category, name)) _toggle(category, name);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OptionsRepository>(
      builder: (context, opts, _) {
        final extras = opts.uncategorizedDrugs;
        final hasLoose = _items.any((p) =>
            p.category == null ||
            p.category!.isEmpty ||
            !ExaminationConstants.medicineCategories.contains(p.category));
        return Column(
          children: [
            for (final category in ExaminationConstants.medicineCategories)
              _panel(
                category,
                ExaminationConstants.medicineCategoryTitle(category),
                opts.drugsIn(category).map((d) => d.name).toList(),
              ),
            if (extras.isNotEmpty || hasLoose)
              _panel(
                '',
                'غير مصنّف',
                extras.map((d) => d.name).toList(),
              ),
          ],
        );
      },
    );
  }

  Widget _panel(
    String category,
    String title,
    List<String> names,
  ) {
    final selected = _items.where((p) {
      if (category.isEmpty) {
        return p.category == null ||
            p.category!.isEmpty ||
            !ExaminationConstants.medicineCategories.contains(p.category);
      }
      return p.category == category;
    }).toList();
    final selectedNames = selected.map((p) => p.drugName).toSet();
    final chipNames = <String>{
      ...names,
      ...selectedNames,
    }.toList();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: selected.isNotEmpty,
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${selected.length}',
                    style: const TextStyle(
                        fontFamily: 'Cairo', color: Colors.white, fontSize: 12),
                  ),
                ),
              const Icon(Icons.expand_more),
            ],
          ),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final name in chipNames)
                    _catalogChip(category, name, selectedNames.contains(name)),
                  if (category.isNotEmpty)
                    InkWell(
                      onTap: () => _addCatalogDrug(category),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 14, color: AppColors.primary),
                            const SizedBox(width: 2),
                            Text('إضافة',
                                style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _catalogChip(String category, String name, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? AppColors.primary : AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => _toggle(category, name),
            child: Text(
              name,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => _deleteCatalogDrug(name),
            child: Icon(Icons.close,
                size: 13,
                color: selected ? Colors.white : AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
