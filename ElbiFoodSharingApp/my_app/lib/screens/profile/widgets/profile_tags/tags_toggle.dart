import 'package:flutter/material.dart';

// =====================================================
// TAGS TOGGLE TAB SWITCHING UI (DIETARY / INTERESTS)
// =====================================================
class TagsToggle extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const TagsToggle({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,

      // toggle background styling
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // dietary tab button
          _button(context, "Dietary", 0),

          // interest tab button
          _button(context, "Interests", 1),
        ],
      ),
    );
  }

  // build toggle button
  Widget _button(BuildContext context, String title, int index) {
    final selected = selectedIndex == index;
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        // tab switch action
        onTap: () => onChanged(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,

          // button styling for selected and unselected states
          decoration: BoxDecoration(
            color: selected ? colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}