import 'package:flutter/material.dart';

class ListItemTileBorderWidget extends StatelessWidget {
  final String title;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool useTopBorder;

  const ListItemTileBorderWidget({
    super.key,
    required this.title,
    this.icon,
    this.onTap,
    this.useTopBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: useTopBorder ? BorderSide(color: dividerColor) : BorderSide.none,
          bottom: BorderSide(color: dividerColor),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                if (icon != null) const SizedBox(width: 16),
                if (icon != null) Icon(icon, size: 20),
                const SizedBox(width: 16),
                Text(title, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
