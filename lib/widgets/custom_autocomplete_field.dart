import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CustomAutocompleteField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final List<String> suggestions;
  final IconData? prefixIcon;
  final String? hint;

  const CustomAutocompleteField({
    super.key,
    required this.label,
    required this.controller,
    required this.suggestions,
    this.prefixIcon,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        Autocomplete<String>(
          initialValue: TextEditingValue(text: controller.text),
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) {
              return suggestions;
            }
            return suggestions.where((s) => s.toLowerCase().contains(textEditingValue.text.toLowerCase()));
          },
          onSelected: (String selection) {
            controller.text = selection;
          },
          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
            // Keep controllers in sync
            textEditingController.addListener(() {
              if (controller.text != textEditingController.text) {
                controller.text = textEditingController.text;
              }
            });
            // Initial sync
            if (textEditingController.text != controller.text) {
              textEditingController.text = controller.text;
            }

            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: AppColors.textLight) : null,
                suffixIcon: Icon(Icons.arrow_drop_down, color: AppColors.textLight),
              ),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200, maxWidth: 350),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final option = options.elementAt(index);
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(option, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
