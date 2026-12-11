import 'package:flutter/material.dart';

class TopToolbar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onToggleLibrary;
  final VoidCallback onToggleProperties;
  final VoidCallback onShowTemplates;
  final ValueChanged<String> onSelectCategory;
  final String selectedCategory;
  final VoidCallback? onOpenLibrary;

  const TopToolbar({
    super.key,
    required this.onToggleLibrary,
    required this.onToggleProperties,
    required this.onShowTemplates,
    required this.onSelectCategory,
    required this.selectedCategory,
    this.onOpenLibrary,
  });

  @override
  Size get preferredSize => const Size.fromHeight(55);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blueGrey[900],
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          // الأزرار العامة في الجانب
          IconButton(
            icon: const Icon(Icons.library_books, color: Colors.white),
            tooltip: 'المكتبة الجانبية',
            onPressed: onToggleLibrary,
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            tooltip: 'الخصائص',
            onPressed: onToggleProperties,
          ),
          IconButton(
            icon: const Icon(Icons.dashboard_customize, color: Colors.white),
            tooltip: 'التشكيلات',
            onPressed: onShowTemplates,
          ),
          const VerticalDivider(color: Colors.white24, indent: 8, endIndent: 8),

          // أزرار التصنيفات في منتصف أعلى الشاشة
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildCategoryButton(context, 'زجاج', 'glass', Icons.window),
                    const SizedBox(width: 6),
                    _buildCategoryButton(context, 'قطاعات ألمنيوم', 'profile', Icons.architecture),
                    const SizedBox(width: 6),
                    _buildCategoryButton(context, 'حديد', 'iron', Icons.fitness_center),
                    const SizedBox(width: 6),
                    _buildCategoryButton(context, 'حشوات وشبك', 'panel', Icons.grid_view),
                    const SizedBox(width: 6),
                    _buildCategoryButton(context, 'إكسسوارات', 'accessory', Icons.settings),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(BuildContext context, String label, String key, IconData icon) {
    final isSelected = selectedCategory == key;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.blue),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isSelected ? Colors.blue.shade700 : Colors.white,
        onPressed: () {
          onSelectCategory(key);
          onOpenLibrary?.call();
        },
      ),
    );
  }
}
