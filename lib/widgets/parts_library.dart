import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/app_database.dart';
import '../models/design_piece.dart';
import '../models/material_catalog.dart';
import '../state/design_controller.dart';

class PartsLibrary extends StatefulWidget {
  final int projectId;
  final String? selectedCategory;
  final ValueChanged<String>? onSelectCategory;

  const PartsLibrary({
    super.key,
    required this.projectId,
    this.selectedCategory,
    this.onSelectCategory,
  });

  @override
  State<PartsLibrary> createState() => _PartsLibraryState();
}

class _PartsLibraryState extends State<PartsLibrary> {
  late String _category;

  @override
  void initState() {
    super.initState();
    _category = widget.selectedCategory ?? 'glass';
  }

  @override
  void didUpdateWidget(covariant PartsLibrary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCategory != null && widget.selectedCategory != _category) {
      _category = widget.selectedCategory!;
    }
  }

  void _setCategory(String cat) {
    setState(() => _category = cat);
    widget.onSelectCategory?.call(cat);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DesignController>();
    List<CatalogItem> currentItems;
    PieceType currentType;

    switch (_category) {
      case 'profile':
        currentItems = DefaultCatalog.profiles;
        currentType = PieceType.profile;
        break;
      case 'iron':
        currentItems = DefaultCatalog.iron;
        currentType = PieceType.profile;
        break;
      case 'panel':
        currentItems = DefaultCatalog.panels;
        currentType = PieceType.panel;
        break;
      case 'accessory':
        currentItems = DefaultCatalog.accessories;
        currentType = PieceType.accessory;
        break;
      case 'glass':
      default:
        currentItems = DefaultCatalog.glass;
        currentType = PieceType.glass;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        children: [
          // أزرار التحكم في مساحة العمل
          Container(
            color: Colors.grey.shade100,
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                _ControlChip(
                  icon: ctrl.showGrid ? Icons.grid_on : Icons.grid_off,
                  label: 'الشبكة',
                  onPressed: () => ctrl.toggleGrid(),
                ),
                _ControlChip(
                  icon: Icons.zoom_in,
                  label: 'تكبير',
                  onPressed: () => ctrl.setZoom(ctrl.zoom * 1.2),
                ),
                _ControlChip(
                  icon: Icons.zoom_out,
                  label: 'تصغير',
                  onPressed: () => ctrl.setZoom(ctrl.zoom / 1.2),
                ),
                _ControlChip(
                  icon: Icons.center_focus_strong,
                  label: 'توسيط',
                  onPressed: () => ctrl.setPan(Offset.zero),
                ),
                _ControlChip(
                  icon: Icons.delete_outline,
                  label: 'حذف',
                  color: Colors.red,
                  onPressed: () {
                    final sel = ctrl.selectedPiece;
                    if (sel != null && sel.id != null) {
                      ctrl.removePiece(sel.id!);
                      context.read<AppDatabase>().deletePiece(sel.id!);
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // تصنيفات المكتبة
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                _CatTab(label: 'زجاج', icon: Icons.window, selected: _category == 'glass', onTap: () => _setCategory('glass')),
                const SizedBox(width: 4),
                _CatTab(label: 'قطاعات', icon: Icons.architecture, selected: _category == 'profile', onTap: () => _setCategory('profile')),
                const SizedBox(width: 4),
                _CatTab(label: 'حديد', icon: Icons.fitness_center, selected: _category == 'iron', onTap: () => _setCategory('iron')),
                const SizedBox(width: 4),
                _CatTab(label: 'حشوات', icon: Icons.dashboard, selected: _category == 'panel', onTap: () => _setCategory('panel')),
                const SizedBox(width: 4),
                _CatTab(label: 'إكسسوارات', icon: Icons.settings, selected: _category == 'accessory', onTap: () => _setCategory('accessory')),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'محتويات القسم (${currentItems.length}) - سحب وإفلات أو إضافة',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          Expanded(
            child: _buildList(context, currentItems, currentType),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
      BuildContext context, List<CatalogItem> items, PieceType type) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (_, i) {
        final it = items[i];
        return Draggable<Map<String, dynamic>>(
          data: {'item': it, 'type': type},
          feedback: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            color: _hex(it.colorHex).withValues(alpha: 0.9),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.drag_indicator, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    it.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.4,
            child: _buildCard(it, () => _addPiece(context, it, type)),
          ),
          child: _buildCard(it, () => _addPiece(context, it, type)),
        );
      },
    );
  }

  Widget _buildCard(CatalogItem it, VoidCallback onAdd) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _hex(it.colorHex),
            border: Border.all(color: Colors.black26, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Icon(
              it.category == 'glass'
                  ? Icons.window
                  : (it.category == 'profile'
                  ? Icons.architecture
                  : (it.category == 'iron' ? Icons.fitness_center : Icons.category)),
              size: 20,
              color: Colors.black54,
            ),
          ),
        ),
        title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        subtitle: Text(
          [
            if (it.code != null) 'كود: ${it.code}',
            if (it.thicknessMm != null) 'سماكة: ${it.thicknessMm} مم',
          ].join(' • '),
          style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.blue, size: 20),
              tooltip: 'إضافة سريعة',
              onPressed: onAdd,
            ),
            const Icon(Icons.drag_indicator, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }

  Future<void> _addPiece(
      BuildContext context, CatalogItem it, PieceType type) async {
    final ctrl = context.read<DesignController>();
    final db = context.read<AppDatabase>();

    final piece = DesignPiece(
      projectId: widget.projectId,
      type: type,
      name: it.name,
      catalogCode: it.code,
      x: 50,
      y: 50,
      width: type == PieceType.glass || type == PieceType.panel
          ? 600
          : (type == PieceType.accessory ? 60 : 350),
      height: type == PieceType.glass || type == PieceType.panel
          ? 800
          : (type == PieceType.accessory ? 60 : 45),
      colorHex: it.colorHex,
      thicknessMm: it.thicknessMm,
      rotation: 0.0,
      extra: {'supplier': it.supplier, 'catalog_id': it.id},
    );

    final id = await db.insertPiece(piece);
    final saved = piece.copyWith(id: id);
    ctrl.addPiece(saved);
  }

  Color _hex(String h) {
    final v = h.replaceAll('#', '');
    return Color(int.parse('FF$v', radix: 16));
  }
}

class _CatTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CatTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.blue.shade50 : Colors.grey.shade100,
          border: Border.all(color: selected ? Colors.blue : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? Colors.blue : Colors.blueGrey),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: selected ? Colors.blue.shade900 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  const _ControlChip({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color ?? Colors.blueGrey),
            const SizedBox(width: 3),
            Text(label, style: TextStyle(fontSize: 11, color: color ?? Colors.black87)),
          ],
        ),
      ),
    );
  }
}
