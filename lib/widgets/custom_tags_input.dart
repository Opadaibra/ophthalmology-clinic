import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CustomTagsInput extends StatefulWidget {
  final String label;
  final List<String> initialTags;
  final List<String> suggestions;
  final Function(List<String>) onTagsChanged;
  final IconData? prefixIcon;
  final bool showSuggestionsAsButtons;
  final void Function(String value)? onDeleteSuggestion;
  final void Function(String value)? onAddSuggestion;
  final bool compact;

  const CustomTagsInput({
    super.key,
    required this.label,
    required this.initialTags,
    required this.suggestions,
    required this.onTagsChanged,
    this.prefixIcon,
    this.showSuggestionsAsButtons = false,
    this.onDeleteSuggestion,
    this.onAddSuggestion,
    this.compact = false,
  });

  @override
  State<CustomTagsInput> createState() => _CustomTagsInputState();
}

class _CustomTagsInputState extends State<CustomTagsInput> {
  late List<String> _tags;
  late List<String> _localSuggestions;

  @override
  void initState() {
    super.initState();
    _tags = List.from(widget.initialTags);
    _localSuggestions = List.from(widget.suggestions);
    _syncSuggestions();
  }

  @override
  void didUpdateWidget(CustomTagsInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameList(oldWidget.initialTags, widget.initialTags)) {
      _tags = List.from(widget.initialTags);
    }
    if (!_sameList(oldWidget.suggestions, widget.suggestions) ||
        !_sameList(oldWidget.initialTags, widget.initialTags)) {
      _localSuggestions = List.from(widget.suggestions);
      _syncSuggestions();
    }
  }

  bool _sameList(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _syncSuggestions() {
    for (var t in _tags) {
      if (!_localSuggestions.contains(t)) {
        _localSuggestions.add(t);
      }
    }
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_tags.contains(tag)) {
        _tags.remove(tag);
      } else {
        _tags.add(tag);
      }
    });
    widget.onTagsChanged(List<String>.from(_tags));
  }

  void _showAddDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة خيار جديد',
            style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'اكتب الخيار الجديد هنا...',
            hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13),
          ),
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
          autofocus: true,
          onSubmitted: (val) {
            _addNewTag(val);
            Navigator.pop(ctx);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء',
                style:
                    TextStyle(fontFamily: 'Cairo', color: AppColors.textLight)),
          ),
          ElevatedButton(
            onPressed: () {
              _addNewTag(ctrl.text);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('إضافة',
                style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _addNewTag(String val) {
    final t = val.trim();
    if (t.isEmpty) return;
    setState(() {
      if (!_localSuggestions.contains(t)) {
        _localSuggestions.add(t);
      }
      if (!_tags.contains(t)) {
        _tags.add(t);
      }
    });
    widget.onAddSuggestion?.call(t);
    widget.onTagsChanged(List<String>.from(_tags));
  }

  Future<void> _deleteSuggestion(String value) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الاقتراح',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text('هل تريد حذف "$value" من الاقتراحات المحفوظة؟',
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
    setState(() {
      _localSuggestions.remove(value);
      _tags.remove(value);
    });
    widget.onTagsChanged(List<String>.from(_tags));
    widget.onDeleteSuggestion?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final padH = widget.compact ? 8.0 : 12.0;
    final padV = widget.compact ? 4.0 : 8.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ..._localSuggestions.map((s) {
              final isSelected = _tags.contains(s);
              final fg = isSelected ? Colors.white : AppColors.textPrimary;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _toggleTag(s),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 180),
                        child: Text(
                          s,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: widget.compact ? 11 : 12,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: fg,
                          ),
                        ),
                      ),
                    ),
                    if (widget.onDeleteSuggestion != null) ...[
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => _deleteSuggestion(s),
                        borderRadius: BorderRadius.circular(10),
                        child: Icon(Icons.close,
                            size: 13,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              );
            }),
            GestureDetector(
              onTap: _showAddDialog,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 14, color: AppColors.primary),
                    const SizedBox(width: 2),
                    Text(
                      'إضافة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: widget.compact ? 11 : 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
