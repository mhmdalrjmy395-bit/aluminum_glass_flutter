import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/app_database.dart';
import '../models/design_piece.dart';
import '../state/design_controller.dart';

class PropertiesPanel extends StatelessWidget {
  final int projectId;
  const PropertiesPanel({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DesignController>();
    final piece = ctrl.selectedPiece;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: Colors.grey.shade300)),
      ),
      child: piece == null
          ? const Center(child: Text('لم يتم تحديد قطعة'))
          : ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(piece.name,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('النوع: ${_typeName(piece.type)}',
              style: const TextStyle(color: Colors.grey)),
          if (piece.catalogCode != null)
            Text('الكود: ${piece.catalogCode}'),
          const Divider(),
          _numField(context, piece, 'الموضع X (مم)', piece.x,
                  (v) => _update(context, piece.copyWith(x: v))),
          _numField(context, piece, 'الموضع Y (مم)', piece.y,
                  (v) => _update(context, piece.copyWith(y: v))),
          _numField(context, piece, 'العرض (مم)', piece.width,
                  (v) => _update(context, piece.copyWith(width: v))),
          _numField(context, piece, 'الارتفاع (مم)', piece.height,
                  (v) => _update(context, piece.copyWith(height: v))),
          _numField(context, piece, 'العدد', piece.quantity.toDouble(),
                  (v) => _update(context, piece.copyWith(quantity: v.toInt()))),
          if (piece.thicknessMm != null)
            _numField(context, piece, 'السماكة (مم)',
                piece.thicknessMm!,
                    (v) => _update(context, piece.copyWith(thicknessMm: v))),
          _numField(context, piece, 'زاوية التدوير', piece.rotation,
                  (v) => _update(context, piece.copyWith(rotation: v))),
          SwitchListTile(
            title: const Text('قفل العنصر'),
            value: piece.locked,
            onChanged: (v) =>
                _update(context, piece.copyWith(locked: v)),
          ),
          const Divider(),
          OutlinedButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('نسخ'),
            onPressed: () => _duplicate(context, piece),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.delete),
            label: const Text('حذف'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              ctrl.removePiece(piece.id!);
              context.read<AppDatabase>().deletePiece(piece.id!);
            },
          ),
        ],
      ),
    );
  }

  Widget _numField(BuildContext context, DesignPiece piece, String label,
      double value, ValueChanged<double> onChanged) {
    final ctrl = TextEditingController(text: value.toStringAsFixed(1));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (v) {
          final n = double.tryParse(v);
          if (n != null) onChanged(n);
        },
      ),
    );
  }

  Future<void> _update(BuildContext context, DesignPiece piece) async {
    final ctrl = context.read<DesignController>();
    final db = context.read<AppDatabase>();
    ctrl.updatePiece(piece);
    await db.updatePiece(piece);
  }

  Future<void> _duplicate(BuildContext context, DesignPiece piece) async {
    final ctrl = context.read<DesignController>();
    final db = context.read<AppDatabase>();
    final copy = piece.copyWith(
      id: null,
      x: piece.x + 30,
      y: piece.y + 30,
      name: '${piece.name} (نسخة)',
    );
    final id = await db.insertPiece(copy);
    ctrl.addPiece(copy.copyWith(id: id));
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
}