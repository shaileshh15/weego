// parent/lib/src/modules/absence_notification/widgets/category_selection.dart
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

class CategorySelection extends StatelessWidget {
  final AbsenceCategory? selectedCategory;
  final Function(AbsenceCategory) onCategorySelected;

  const CategorySelection({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildCategoryTile(
          context: context,
          title: 'First half unavailable',
          category: AbsenceCategory.firstHalf,
        ),
        const SizedBox(height: 16),
        _buildCategoryTile(
          context: context,
          title: 'Second half unavailable',
          category: AbsenceCategory.secondHalf,
        ),
        const SizedBox(height: 16),
        _buildCategoryTile(
          context: context,
          title: 'Fullday unavailable',
          category: AbsenceCategory.fullDay,
        ),
      ],
    );
  }

  Widget _buildCategoryTile({
    required BuildContext context,
    required String title,
    required AbsenceCategory category,
  }) {
    final isSelected = selectedCategory == category;

    return GestureDetector(
      onTap: () => onCategorySelected(category),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFF6FBF2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF76B947) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: isSelected ? const Color(0xFF76B947) : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(
                        Icons.check,
                        size: 16,
                        color: Color(0xFF76B947),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}