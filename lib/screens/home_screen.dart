import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/app_database.dart';
import '../models/project.dart';
import '../widgets/project_card.dart';
import 'design_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Project> _projects = [];
  final TextEditingController _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final db = context.read<AppDatabase>();
    final list = await db.getAllProjects();
    if (!mounted) return;
    setState(() => _projects = list);
  }

  Future<void> _createProject() async {
    final nameCtrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مشروع جديد'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'اسم المشروع',
            hintText: 'مثال: طاق غرفة النوم',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              final v = nameCtrl.text.trim();
              if (v.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('الرجاء إدخال اسم المشروع')),
                );
                return;
              }
              Navigator.pop(ctx, v);
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
    if (name == null || !mounted) return;

    final db = context.read<AppDatabase>();
    final id = await db.insertProject(Project(name: name));
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DesignScreen(projectId: id, projectName: name),
      ),
    ).then((_) => _load());
  }

  Future<void> _openProject(Project p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DesignScreen(projectId: p.id!, projectName: p.name),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _renameProject(Project p) async {
    final ctrl = TextEditingController(text: p.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة تسمية'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('حفظ')),
        ],
      ),
    );
    if (newName == null || newName.isEmpty || !mounted) return;
    final db = context.read<AppDatabase>();
    await db.updateProject(p.copyWith(name: newName));
    if (mounted) _load();
  }

  Future<void> _deleteProject(Project p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المشروع'),
        content: Text('هل تريد حذف "${p.name}"؟ لا يمكن التراجع.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final db = context.read<AppDatabase>();
    await db.deleteProject(p.id!);
    if (mounted) _load();
  }

  List<Project> get _filtered => _search.isEmpty
      ? _projects
      : _projects
      .where((p) => p.name.toLowerCase().contains(_search.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استوديو تصميم الطياق'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ابحث عن مشروع...',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.design_services,
                      size: 72, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    _projects.isEmpty
                        ? 'لا توجد مشاريع بعد'
                        : 'لا توجد نتائج',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => ProjectCard(
                project: _filtered[i],
                onTap: () => _openProject(_filtered[i]),
                onRename: () => _renameProject(_filtered[i]),
                onDelete: () => _deleteProject(_filtered[i]),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createProject,
        icon: const Icon(Icons.add),
        label: const Text('مشروع جديد'),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}
