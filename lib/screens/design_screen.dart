import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import '../database/app_database.dart';
import '../models/design_piece.dart';
import '../models/project.dart';
import '../state/design_controller.dart';
import '../widgets/top_toolbar.dart';
import '../widgets/design_canvas.dart';
import '../widgets/parts_library.dart';
import '../widgets/properties_panel.dart';
import '../services/image_exporter.dart';

class DesignScreen extends StatefulWidget {
  final int projectId;
  final String projectName;

  const DesignScreen({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  State<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends State<DesignScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  bool _libraryOpen = false;
  bool _propertiesOpen = false;
  String _selectedCategory = 'glass';

  @override
  void initState() {
    super.initState();
    _loadPieces();
  }

  Future<void> _loadPieces() async {
    final db = context.read<AppDatabase>();
    final pieces = await db.getPiecesForProject(widget.projectId);
    if (!mounted) return;
    context.read<DesignController>().loadPieces(pieces);
  }

  Future<void> _save() async {
    final db = context.read<AppDatabase>();
    final ctrl = context.read<DesignController>();
    await db.deletePiecesForProject(widget.projectId);
    for (final p in ctrl.pieces) {
      await db.insertPiece(DesignPiece(
        projectId: widget.projectId,
        type: p.type,
        name: p.name,
        catalogCode: p.catalogCode,
        x: p.x,
        y: p.y,
        width: p.width,
        height: p.height,
        rotation: p.rotation,
        quantity: p.quantity,
        colorHex: p.colorHex,
        thicknessMm: p.thicknessMm,
        cutAngleStart: p.cutAngleStart,
        cutAngleEnd: p.cutAngleEnd,
        locked: p.locked,
        extra: p.extra,
      ));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ المشروع')),
    );
  }

  Future<void> _exportImage() async {
    try {
      final boundary = _canvasKey.currentContext?.findRenderObject()
      as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      await ImageExporter.saveToGallery(
        Uint8List.view(bytes.buffer),
        widget.projectName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ الصورة في المعرض')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل التصدير: $e')),
      );
    }
  }

  Future<void> _showCutList() async {
    final pieces = context.read<DesignController>().pieces;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('كشف القطع'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: DataTable(
              columns: const [
                DataColumn(label: Text('الاسم')),
                DataColumn(label: Text('النوع')),
                DataColumn(label: Text('العرض'), numeric: true),
                DataColumn(label: Text('الارتفاع'), numeric: true),
                DataColumn(label: Text('العدد'), numeric: true),
              ],
              rows: pieces
                  .map((p) => DataRow(cells: [
                DataCell(Text(p.name)),
                DataCell(Text(_typeName(p.type))),
                DataCell(Text('${p.width.toStringAsFixed(0)} مم')),
                DataCell(Text('${p.height.toStringAsFixed(0)} مم')),
                DataCell(Text('${p.quantity}')),
              ]))
                  .toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق')),
        ],
      ),
    );
  }

  Future<void> _showTemplatesDialog() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('التشكيلات والنماذج الجاهزة'),
        content: SizedBox(
          width: 450,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.window, color: Colors.blue),
                title: const Text('نافذة سحاب ضلفتين (150 × 120 سم)'),
                subtitle: const Text('إطار خارجي مع ضلفتين سحاب وزجاج'),
                onTap: () {
                  Navigator.pop(ctx);
                  _loadTemplateSlidingWindow();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.door_front_door, color: Colors.green),
                title: const Text('باب مفصلي مفرد (90 × 210 سم)'),
                subtitle: const Text('باب ألمنيوم مع زجاج وحشوة'),
                onTap: () {
                  Navigator.pop(ctx);
                  _loadTemplateHingedDoor();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.grid_view, color: Colors.orange),
                title: const Text('واجهة زجاجية ثابتة (180 × 240 سم)'),
                subtitle: const Text('ثلاث ألواح زجاجية مقسمة'),
                onTap: () {
                  Navigator.pop(ctx);
                  _loadTemplateFacade();
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadTemplateSlidingWindow() async {
    final db = context.read<AppDatabase>();
    final ctrl = context.read<DesignController>();

    final pieces = [
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.profile,
        name: 'إطار خارجي سحاب',
        x: 50,
        y: 50,
        width: 1500,
        height: 1200,
        colorHex: '#455A64',
      ),
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.glass,
        name: 'زجاج ضلفة يمنى',
        x: 70,
        y: 70,
        width: 700,
        height: 1060,
        colorHex: '#E3F2FD',
        thicknessMm: 6,
      ),
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.glass,
        name: 'زجاج ضلفة يسرى',
        x: 780,
        y: 70,
        width: 700,
        height: 1060,
        colorHex: '#64B5F6',
        thicknessMm: 6,
      ),
    ];

    for (var p in pieces) {
      final id = await db.insertPiece(p);
      ctrl.addPiece(p.copyWith(id: id));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تحميل تشكيلة نافذة سحاب ضلفتين بنجاح')),
    );
  }

  Future<void> _loadTemplateHingedDoor() async {
    final db = context.read<AppDatabase>();
    final ctrl = context.read<DesignController>();

    final pieces = [
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.profile,
        name: 'إطار باب مفصلي',
        x: 100,
        y: 50,
        width: 900,
        height: 2100,
        colorHex: '#37474F',
      ),
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.glass,
        name: 'زجاج علوي للباب',
        x: 120,
        y: 70,
        width: 860,
        height: 1200,
        colorHex: '#E3F2FD',
        thicknessMm: 6,
      ),
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.panel,
        name: 'حشوة سفلية للباب',
        x: 120,
        y: 1290,
        width: 860,
        height: 840,
        colorHex: '#BCAAA4',
        thicknessMm: 18,
      ),
    ];

    for (var p in pieces) {
      final id = await db.insertPiece(p);
      ctrl.addPiece(p.copyWith(id: id));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تحميل تشكيلة باب مفصلي بنجاح')),
    );
  }

  Future<void> _loadTemplateFacade() async {
    final db = context.read<AppDatabase>();
    final ctrl = context.read<DesignController>();

    final pieces = [
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.profile,
        name: 'إطار واجهة رئيسي',
        x: 50,
        y: 50,
        width: 1800,
        height: 2400,
        colorHex: '#263238',
      ),
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.glass,
        name: 'لوح زجاج 1',
        x: 70,
        y: 70,
        width: 550,
        height: 2260,
        colorHex: '#E0F7FA',
        thicknessMm: 8,
      ),
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.glass,
        name: 'لوح زجاج 2',
        x: 630,
        y: 70,
        width: 550,
        height: 2260,
        colorHex: '#E0F7FA',
        thicknessMm: 8,
      ),
      DesignPiece(
        projectId: widget.projectId,
        type: PieceType.glass,
        name: 'لوح زجاج 3',
        x: 1190,
        y: 70,
        width: 550,
        height: 2260,
        colorHex: '#E0F7FA',
        thicknessMm: 8,
      ),
    ];

    for (var p in pieces) {
      final id = await db.insertPiece(p);
      ctrl.addPiece(p.copyWith(id: id));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تحميل تشكيلة واجهة زجاجية بنجاح')),
    );
  }

  Future<void> _showAllProjectsDialog() async {
    final db = context.read<AppDatabase>();
    final projects = await db.getAllProjects();
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('قائمة المشاريع وبياناتها'),
        content: SizedBox(
          width: 500,
          height: 400,
          child: projects.isEmpty
              ? const Center(child: Text('لا توجد مشاريع مسجلة'))
              : ListView.builder(
            itemCount: projects.length,
            itemBuilder: (_, i) {
              final p = projects[i];
              return FutureBuilder<List<DesignPiece>>(
                future: db.getPiecesForProject(p.id!),
                builder: (context, snapshot) {
                  final piecesCount = snapshot.data?.length ?? 0;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('${p.id}'),
                      ),
                      title: Text(p.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          'عدد القطع: $piecesCount | آخر تعديل: ${p.updatedAt.toLocal().toString().split('.').first}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () async {
                        Navigator.pop(ctx);
                        final pieces = snapshot.data ??
                            await db.getPiecesForProject(p.id!);
                        if (!mounted) return;
                        _showProjectDetailsDialog(p, pieces);
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Future<void> _showProjectDetailsDialog(
      Project p, List<DesignPiece> pieces) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('بيانات المشروع: ${p.name}'),
        content: SizedBox(
          width: 500,
          height: 400,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('معرف المشروع (ID): ${p.id}'),
                Text('اسم المشروع: ${p.name}'),
                Text(
                    'تاريخ الإنشاء: ${p.createdAt.toLocal().toString().split('.').first}'),
                Text(
                    'آخر تحديث: ${p.updatedAt.toLocal().toString().split('.').first}'),
                const Divider(),
                const Text('قائمة القطع في المشروع:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                pieces.isEmpty
                    ? const Text('لا توجد قطع مصممة في هذا المشروع.')
                    : Column(
                  children: pieces
                      .map((piece) => ListTile(
                    dense: true,
                    title: Text(piece.name),
                    subtitle: Text(
                        'العرض: ${piece.width} مم | الارتفاع: ${piece.height} مم | العدد: ${piece.quantity}'),
                  ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  String _typeName(PieceType t) {
    switch (t) {
      case PieceType.glass:
        return 'زجاج';
      case PieceType.profile:
        return 'قطاع';
      case PieceType.panel:
        return 'حشوة';
      case PieceType.screen:
        return 'شبك';
      case PieceType.accessory:
        return 'إكسسوار';
    }
  }

  Future<void> _showRenameDialog() async {
    final controller = TextEditingController(text: widget.projectName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل اسم المشروع'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'اسم المشروع الجديد'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                final db = context.read<AppDatabase>();
                final projects = await db.getAllProjects();
                final current = projects.firstWhere(
                  (p) => p.id == widget.projectId,
                  orElse: () => Project(
                    id: widget.projectId,
                    name: widget.projectName,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                );
                await db.updateProject(current.copyWith(name: newName));
                if (mounted) {
                  Navigator.pop(ctx);
                  setState(() {});
                }
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteProjectDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المشروع'),
        content: const Text('هل أنت متأكد من حذف هذا المشروع نهائياً؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final db = context.read<AppDatabase>();
      await db.deleteProject(widget.projectId);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _showResetCanvasDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة تعيين لوحة العمل'),
        content: const Text('هل تريد مسح جميع القطع الحالية في التصميم؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('مسح اللوحة'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final db = context.read<AppDatabase>();
      await db.deletePiecesForProject(widget.projectId);
      if (mounted) {
        context.read<DesignController>().loadPieces([]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          await _save();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.projectName),
          actions: [
            IconButton(
              icon: const Icon(Icons.folder_shared),
              tooltip: 'عرض المشاريع وبياناتها',
              onPressed: _showAllProjectsDialog,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              tooltip: 'خيارات إضافية',
              onSelected: (value) async {
                switch (value) {
                  case 'export':
                    await _exportImage();
                    break;
                  case 'save':
                    await _save();
                    break;
                  case 'share':
                    _showCutList();
                    break;
                  case 'edit':
                    await _showRenameDialog();
                    break;
                  case 'delete':
                    await _showDeleteProjectDialog();
                    break;
                  case 'reset':
                    await _showResetCanvasDialog();
                    break;
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'export', child: Row(children: [Icon(Icons.photo_camera, size: 18), SizedBox(width: 8), Text('التصدير')])),
                const PopupMenuItem(value: 'save', child: Row(children: [Icon(Icons.save, size: 18), SizedBox(width: 8), Text('الحفظ')])),
                const PopupMenuItem(value: 'share', child: Row(children: [Icon(Icons.share, size: 18), SizedBox(width: 8), Text('المشاركة (كشف القطع)')])),
                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('التعديل (تسمية)')])),
                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('الحذف', style: TextStyle(color: Colors.red))])),
                const PopupMenuItem(value: 'reset', child: Row(children: [Icon(Icons.refresh, size: 18), SizedBox(width: 8), Text('إعادة تعيين (مسح اللوحة)')])),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.save),
              tooltip: 'حفظ',
              onPressed: _save,
            ),
            IconButton(
              icon: const Icon(Icons.photo_camera),
              tooltip: 'تصدير صورة',
              onPressed: _exportImage,
            ),
            IconButton(
              icon: const Icon(Icons.list_alt),
              tooltip: 'كشف القطع',
              onPressed: _showCutList,
            ),
          ],
        ),
        body: Column(
          children: [
            TopToolbar(
              onToggleLibrary: () =>
                  setState(() => _libraryOpen = !_libraryOpen),
              onToggleProperties: () =>
                  setState(() => _propertiesOpen = !_propertiesOpen),
              onShowTemplates: _showTemplatesDialog,
              selectedCategory: _selectedCategory,
              onSelectCategory: (cat) => setState(() => _selectedCategory = cat),
              onOpenLibrary: () => setState(() => _libraryOpen = true),
            ),
            Expanded(
              child: Row(
                children: [
                  if (_libraryOpen)
                    SizedBox(
                      width: 260,
                      child: PartsLibrary(
                        projectId: widget.projectId,
                        selectedCategory: _selectedCategory,
                        onSelectCategory: (cat) => setState(() => _selectedCategory = cat),
                      ),
                    ),
                  Expanded(
                    child: RepaintBoundary(
                      key: _canvasKey,
                      child: DesignCanvas(projectId: widget.projectId),
                    ),
                  ),
                  if (_propertiesOpen)
                    SizedBox(
                      width: 280,
                      child: PropertiesPanel(projectId: widget.projectId),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
