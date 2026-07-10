import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/examination_constants.dart';
import '../data/models/prescription_model.dart';
import '../data/repositories/options_repository.dart';
import 'custom_text_field.dart';
import 'custom_autocomplete_field.dart';

class PrescriptionWidget extends StatefulWidget {
  final List<PrescriptionModel> prescriptions;
  final Function(List<PrescriptionModel>) onChanged;

  PrescriptionWidget({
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

  void _addDrug() {
    setState(() {
      _items.add(PrescriptionModel.empty());
    });
    widget.onChanged(_items);
  }

  void _removeDrug(int index) {
    setState(() {
      _items.removeAt(index);
    });
    widget.onChanged(_items);
  }

  void _update(int index, PrescriptionModel updated) {
    setState(() {
      _items[index] = updated;
    });
    widget.onChanged(_items);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.medication_rounded, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text(
              'الأدوية الموصوفة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Spacer(),
            TextButton.icon(
              onPressed: _addDrug,
              icon: Icon(Icons.add_circle_outline, size: 16),
              label: Text(
                'إضافة دواء',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        SizedBox(height: 8),
        if (_items.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border, style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                Icon(Icons.medication_outlined, color: AppColors.textLight, size: 32),
                SizedBox(height: 8),
                Text(
                  'لا توجد أدوية مضافة\nاضغط "إضافة دواء" لإضافة دواء جديد',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => SizedBox(height: 8),
            itemBuilder: (context, index) {
              return _DrugCard(
                index: index,
                item: _items[index],
                onChanged: (updated) => _update(index, updated),
                onRemove: () => _removeDrug(index),
              );
            },
          ),
      ],
    );
  }
}

class _DrugCard extends StatefulWidget {
  final int index;
  final PrescriptionModel item;
  final Function(PrescriptionModel) onChanged;
  final VoidCallback onRemove;

  _DrugCard({
    required this.index,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_DrugCard> createState() => _DrugCardState();
}

class _DrugCardState extends State<_DrugCard> {
  late TextEditingController _nameCtrl;
  late TextEditingController _dosageCtrl;
  late TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item.drugName);
    _dosageCtrl = TextEditingController(text: widget.item.dosage);
    _notesCtrl = TextEditingController(text: widget.item.notes);

    _nameCtrl.addListener(_notify);
    _dosageCtrl.addListener(_notify);
    _notesCtrl.addListener(_notify);
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_notify);
    _dosageCtrl.removeListener(_notify);
    _notesCtrl.removeListener(_notify);
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _notify() {
    widget.onChanged(widget.item.copyWith(
      drugName: _nameCtrl.text,
      dosage: _dosageCtrl.text,
      notes: _notesCtrl.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primaryVeryLight, width: 1.5),
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // رأس البطاقة
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryVeryLight,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${widget.index + 1}',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  'وصف الدواء',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                Spacer(),
                IconButton(
                  onPressed: widget.onRemove,
                  icon: Icon(Icons.delete_outline, color: AppColors.danger, size: 18),
                  tooltip: 'حذف الدواء',
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(minWidth: 28, minHeight: 28),
                ),
              ],
            ),
          ),
          // محتوى البطاقة
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Consumer<OptionsRepository>(
                        builder: (context, opts, child) {
                          return CustomAutocompleteField(
                            label: 'اسم الدواء',
                            controller: _nameCtrl,
                            suggestions: opts.drugs,
                            prefixIcon: Icons.medication,
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: CustomTextField(
                        label: 'الجرعة',
                        controller: _dosageCtrl,
                        hint: 'مثال: قطرة واحدة',
                        onChanged: (_) => _notify(),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                // التكرار
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التكرار',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: ExaminationConstants.frequencies.map((f) {
                        final isSelected = widget.item.frequency == f;
                        return GestureDetector(
                          onTap: () => widget.onChanged(widget.item.copyWith(frequency: f)),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 120),
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.success : AppColors.unselectedButton,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isSelected ? AppColors.success : AppColors.border,
                              ),
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                // المدة
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المدة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: ExaminationConstants.treatmentDurations.map((d) {
                        final isSelected = widget.item.duration == d;
                        return GestureDetector(
                          onTap: () => widget.onChanged(widget.item.copyWith(duration: d)),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 120),
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.warning : AppColors.unselectedButton,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isSelected ? AppColors.warning : AppColors.border,
                              ),
                            ),
                            child: Text(
                              d,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                CustomTextField(
                  label: 'ملاحظات الدواء',
                  controller: _notesCtrl,
                  isMultiline: true,
                  maxLines: 2,
                  hint: 'تعليمات إضافية...',
                  onChanged: (_) => _notify(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}