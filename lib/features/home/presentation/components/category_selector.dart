import 'package:flutter/material.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selectedCategory,
    required this.onSelect,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelect;

  static const _categories = <Map<String, dynamic>>[
    {'label': 'All', 'icon': Icons.apps_rounded},
    {'label': 'Fiction', 'icon': Icons.menu_book_rounded},
    {'label': 'Science', 'icon': Icons.science_rounded},
    {'label': 'History', 'icon': Icons.history_edu_rounded},
    {'label': 'Kids', 'icon': Icons.child_care_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Row(
        children: _categories.map((category) {
          final label = category['label'] as String;
          final icon = category['icon'] as IconData;
          final selected = selectedCategory == label;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 6),
                  Text(label),
                ],
              ),
              selected: selected,
              onSelected: (_) => onSelect(label),
              selectedColor: const Color(0xFF6366F1).withOpacity(0.15),
              labelStyle: TextStyle(
                color: selected ? const Color(0xFF6366F1) : Colors.grey[700],
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              backgroundColor: Colors.grey.withOpacity(0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFF6366F1)
                      : Colors.grey.withOpacity(0.2),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
