import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CustomTagsInput extends StatefulWidget {
  final String label;
  final List<String> initialTags;
  final List<String> suggestions;
  final Function(List<String>) onTagsChanged;
  final IconData? prefixIcon;
  final bool showSuggestionsAsButtons;

  const CustomTagsInput({
    super.key,
    required this.label,
    required this.initialTags,
    required this.suggestions,
    required this.onTagsChanged,
    this.prefixIcon,
    this.showSuggestionsAsButtons = false,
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
    if (oldWidget.suggestions != widget.suggestions) {
      _localSuggestions = List.from(widget.suggestions);
      _syncSuggestions();
    }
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
    widget.onTagsChanged(_tags);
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
    if (t.isNotEmpty) {
      setState(() {
        if (!_localSuggestions.contains(t)) {
          _localSuggestions.add(t);
        }
        if (!_tags.contains(t)) {
          _tags.add(t);
        }
      });
      widget.onTagsChanged(_tags);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          spacing: 8,
          runSpacing: 8,
          children: [
            ..._localSuggestions.map((s) {
              final isSelected = _tags.contains(s);
              return GestureDetector(
                onTap: () => _toggleTag(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.primary : AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border),
                  ),
                  child: Text(
                    s,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }),
            GestureDetector(
              onTap: _showAddDialog,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 16, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      'إضافة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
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
