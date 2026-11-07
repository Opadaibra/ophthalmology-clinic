import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'custom_text_field.dart';

/// حقل نصي وتحتَه أزرار الاقتراحات المحفوظة سابقاً.
/// [asList] يضيف الاقتراح إلى النص ويفصله بفاصلة، وإلا يستبدل النص بالكامل.
class SuggestionTextField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final List<String> suggestions;
  final String? hint;
  final IconData? prefixIcon;
  final int maxLines;
  final bool asList;
  final void Function(String suggestion)? onDelete;
  final VoidCallback? onDeleteAll;

  const SuggestionTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.suggestions,
    this.hint,
    this.prefixIcon,
    this.maxLines = 2,
    this.asList = true,
    this.onDelete,
    this.onDeleteAll,
  });

  @override
  State<SuggestionTextField> createState() => _SuggestionTextFieldState();
}

class _SuggestionTextFieldState extends State<SuggestionTextField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(SuggestionTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<String> _parts(String text) {
    return text
        .split(RegExp(r'[،,\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  bool _isSelected(String suggestion) {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return false;
    if (!widget.asList) return text == suggestion;
    return _parts(text).contains(suggestion);
  }

  void _apply(String suggestion) {
    final current = widget.controller.text.trim();
    String next;
    if (!widget.asList) {
      next = current == suggestion ? '' : suggestion;
    } else {
      final parts = _parts(current);
      if (parts.contains(suggestion)) {
        parts.remove(suggestion);
      } else {
        parts.add(suggestion);
      }
      next = parts.join('، ');
    }
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = widget.suggestions
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: widget.label,
          controller: widget.controller,
          prefixIcon: widget.prefixIcon,
          hint: widget.hint,
          isMultiline: widget.maxLines > 1,
          maxLines: widget.maxLines,
        ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          if (widget.onDeleteAll != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: widget.onDeleteAll,
                icon: const Icon(Icons.delete_sweep_outlined, size: 16),
                label: const Text(
                  'حذف الكل',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((suggestion) {
              final selected = _isSelected(suggestion);
              final fg = selected ? Colors.white : AppColors.textPrimary;
              return Tooltip(
                message: suggestion,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  constraints: const BoxConstraints(maxWidth: 340),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: InkWell(
                          onTap: () => _apply(suggestion),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 4),
                            child: Text(
                              suggestion,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: fg,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.onDelete != null)
                        InkWell(
                          onTap: () => widget.onDelete!(suggestion),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.close,
                              size: 14,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
