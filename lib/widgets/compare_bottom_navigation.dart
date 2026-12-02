import 'package:flutter/material.dart';

class CompareBottomNavigation extends StatelessWidget {
  const CompareBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const destinationLabels = [
    'Home',
    'Compare',
    'Offers',
    'Orders',
    'You',
  ];

  static const _icons = [
    Icons.home_outlined,
    Icons.swap_vert_rounded,
    Icons.sell_outlined,
    Icons.shopping_bag_outlined,
    Icons.person_outline_rounded,
  ];

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      height: 54,
      margin: const EdgeInsets.fromLTRB(5, 0, 5, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAF1),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFD4D5C9), width: .8),
      ),
      child: Row(
        children: [
          for (var index = 0; index < destinationLabels.length; index++)
            Expanded(
              child: _NavigationItem(
                icon: _icons[index],
                label: destinationLabels[index],
                selected: selectedIndex == index,
                onTap: () => onSelected(index),
              ),
            ),
        ],
      ),
    ),
  );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    key: ValueKey('bottom_nav_$label'),
    button: true,
    label: label,
    selected: selected,
    onTap: onTap,
    child: InkWell(
      excludeFromSemantics: true,
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Center(
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF292D23) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20,
            color: selected ? const Color(0xFFFAFAF1) : const Color(0xFF34372C),
          ),
        ),
      ),
    ),
  );
}
