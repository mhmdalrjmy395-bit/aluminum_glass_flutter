import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/app_database.dart';
import '../models/design_piece.dart';
import '../models/material_catalog.dart';
import '../state/design_controller.dart';

class DesignCanvas extends StatefulWidget {
  final int projectId;
  const DesignCanvas({super.key, required this.projectId});

  @override
  State<DesignCanvas> createState() => _DesignCanvasState();
}

class _DesignCanvasState extends State<DesignCanvas> {
  Offset? _dragStart;
  Offset? _pieceDragStart;
  int? _draggingPieceId;
  String? _draggingPieceName;
  String? _activeHandle; // 'TL', 'TR', 'BL', 'BR', 'ROTATE'
  DesignPiece? _resizingPieceInitial;
  bool _isOrbitMode = false;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DesignController>();
    return DragTarget<Map<String, dynamic>>(
      onAcceptWithDetails: (details) async {
        final data = details.data;
        final CatalogItem it = data['item'];
        final PieceType type = data['type'];

        final RenderBox renderBox = context.findRenderObject() as RenderBox;
        final localPos = renderBox.globalToLocal(details.offset);
        final worldPos = _screenToWorld(localPos, ctrl);

        final piece = DesignPiece(
          projectId: widget.projectId,
          type: type,
          name: it.name,
          catalogCode: it.code,
          x: worldPos.dx,
          y: worldPos.dy,
          width: type == PieceType.glass || type == PieceType.panel
              ? 600
              : (type == PieceType.accessory ? 60 : 2000),
          height: type == PieceType.glass || type == PieceType.panel
              ? 800
              : (type == PieceType.accessory ? 60 : 80),
          colorHex: it.colorHex,
          thicknessMm: it.thicknessMm,
          rotation: 0.0,
          extra: {'supplier': it.supplier, 'catalog_id': it.id},
        );

        final db = context.read<AppDatabase>();
        final id = await db.insertPiece(piece);
        final saved = piece.copyWith(id: id);
        ctrl.addPiece(saved);
      },
      builder: (context, candidateData, rejectedData) {
        return GestureDetector(
          onScaleStart: (d) {
            final local = d.localFocalPoint;
            final world = _screenToWorld(local, ctrl);

            if (_isOrbitMode || d.pointerCount >= 2) {
              setState(() {
                _dragStart = local;
              });
              return;
            }

            if (d.pointerCount == 1) {
              // 1. Check if clicking on rotation handle of selected piece
              if (ctrl.selectedPiece != null) {
                final sel = ctrl.selectedPiece!;
                if (_hitTestRotateHandle(world, sel)) {
                  setState(() {
                    _activeHandle = 'ROTATE';
                    _resizingPieceInitial = sel;
                    _dragStart = local;
                  });
                  return;
                }

                // Check resize handles
                final handleHit = _hitTestHandles(world, sel);
                if (handleHit != null) {
                  setState(() {
                    _activeHandle = handleHit;
                    _resizingPieceInitial = sel;
                    _dragStart = local;
                  });
                  return;
                }
              }

              // 2. Check piece hit (select & move)
              final hit = _hitTest(world, ctrl.pieces);
              if (hit != null && !hit.locked) {
                ctrl.selectPiece(hit.id);
                setState(() {
                  _activeHandle = null;
                  _draggingPieceId = hit.id;
                  _draggingPieceName = hit.name;
                  _pieceDragStart = Offset(hit.x, hit.y);
                  _dragStart = local;
                });
              } else {
                ctrl.selectPiece(null);
                setState(() {
                  _activeHandle = null;
                  _dragStart = local;
                  _pieceDragStart = null;
                  _draggingPieceId = null;
                  _draggingPieceName = null;
                });
              }
            }
          },
          onScaleUpdate: (d) {
            if (_isOrbitMode || d.pointerCount >= 2) {
              if (_dragStart != null) {
                final delta = d.localFocalPoint - _dragStart!;
                ctrl.rotate(delta.dx, delta.dy);
              }
              if (d.scale != 1.0) {
                ctrl.setZoom(ctrl.zoom * (d.scale > 1 ? 1.03 : 0.97));
              }
              setState(() {
                _dragStart = d.localFocalPoint;
              });
              return;
            }

            if (d.pointerCount == 1 && _dragStart != null) {
              final local = d.localFocalPoint;
              final world = _screenToWorld(local, ctrl);
              final delta = local - _dragStart!;
              final worldDelta = delta / ctrl.zoom;

              if (_activeHandle == 'ROTATE' && _resizingPieceInitial != null) {
                // تدوير القطعة مباشرة باللمس من الشاشة
                final p = _resizingPieceInitial!;
                final cx = p.x + p.width / 2;
                final cy = p.y + p.height / 2;
                final angle = math.atan2(world.dy - cy, world.dx - cx) - math.pi / 2;
                ctrl.updatePiece(p.copyWith(rotation: angle));
              } else if (_activeHandle != null && _resizingPieceInitial != null) {
                final p = _resizingPieceInitial!;
                double newX = p.x;
                double newY = p.y;
                double newW = p.width;
                double newH = p.height;

                if (_activeHandle == 'BR') {
                  newW = (p.width + worldDelta.dx).clamp(50.0, 10000.0);
                  newH = (p.height + worldDelta.dy).clamp(50.0, 10000.0);
                } else if (_activeHandle == 'BL') {
                  final potentialW = p.width - worldDelta.dx;
                  if (potentialW >= 50.0) {
                    newX = p.x + worldDelta.dx;
                    newW = potentialW;
                  }
                  newH = (p.height + worldDelta.dy).clamp(50.0, 10000.0);
                } else if (_activeHandle == 'TR') {
                  newW = (p.width + worldDelta.dx).clamp(50.0, 10000.0);
                  final potentialH = p.height - worldDelta.dy;
                  if (potentialH >= 50.0) {
                    newY = p.y + worldDelta.dy;
                    newH = potentialH;
                  }
                } else if (_activeHandle == 'TL') {
                  final potentialW = p.width - worldDelta.dx;
                  if (potentialW >= 50.0) {
                    newX = p.x + worldDelta.dx;
                    newW = potentialW;
                  }
                  final potentialH = p.height - worldDelta.dy;
                  if (potentialH >= 50.0) {
                    newY = p.y + worldDelta.dy;
                    newH = potentialH;
                  }
                }

                ctrl.updatePiece(p.copyWith(
                  x: newX,
                  y: newY,
                  width: newW,
                  height: newH,
                ));
              } else if (_draggingPieceId != null && _pieceDragStart != null) {
                final piece = ctrl.pieces
                    .firstWhere((p) => p.id == _draggingPieceId);
                ctrl.updatePiece(piece.copyWith(
                  x: _pieceDragStart!.dx + worldDelta.dx,
                  y: _pieceDragStart!.dy + worldDelta.dy,
                ));
              } else {
                ctrl.setPan(ctrl.pan + delta);
                setState(() {
                  _dragStart = local;
                });
              }
            }
          },
          onScaleEnd: (_) {
            setState(() {
              _dragStart = null;
              _pieceDragStart = null;
              _draggingPieceId = null;
              _draggingPieceName = null;
              _activeHandle = null;
              _resizingPieceInitial = null;
            });
          },
          child: Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    color: Colors.white,
                    child: Center(
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..translate(ctrl.pan.dx, ctrl.pan.dy)
                          ..rotateX(ctrl.rotationX)
                          ..rotateY(ctrl.rotationY)
                          ..scale(ctrl.zoom),
                        alignment: Alignment.center,
                        child: CustomPaint(
                          size: Size(constraints.maxWidth, constraints.maxHeight),
                          painter: _CanvasPainter(
                            pieces: ctrl.pieces,
                            selectedId: ctrl.selectedPieceId,
                            showGrid: ctrl.showGrid,
                            zoom: ctrl.zoom,
                            draggingPieceId: _draggingPieceId,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              // لوحة التحكم السريعة للتدوير ثلاثي الأبعاد
              Positioned(
                bottom: 16,
                right: 16,
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: Colors.white.withValues(alpha: 0.95),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'تدوير ثلاثي الأبعاد (من جميع الاتجاهات)',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_upward, size: 20),
                              tooltip: 'مواجهة لأعلى',
                              onPressed: () => ctrl.setRotation(ctrl.rotationX - 0.2, ctrl.rotationY),
                            ),
                            IconButton(
                              icon: const Icon(Icons.rotate_left, size: 20),
                              tooltip: 'تدوير لليسار',
                              onPressed: () => ctrl.setRotation(ctrl.rotationX, ctrl.rotationY - 0.2),
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh, size: 20),
                              tooltip: 'إعادة ضبط العرض',
                              onPressed: () => ctrl.resetView(),
                            ),
                            IconButton(
                              icon: const Icon(Icons.rotate_right, size: 20),
                              tooltip: 'تدوير لليمين',
                              onPressed: () => ctrl.setRotation(ctrl.rotationX, ctrl.rotationY + 0.2),
                            ),
                            IconButton(
                              icon: const Icon(Icons.arrow_downward, size: 20),
                              tooltip: 'مواجهة لأسفل',
                              onPressed: () => ctrl.setRotation(ctrl.rotationX + 0.2, ctrl.rotationY),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FilterChip(
                              label: Text(_isOrbitMode ? 'وضع التدوير الحر: مفعل' : 'وضع التدوير الحر: معطل'),
                              selected: _isOrbitMode,
                              onSelected: (val) => setState(() => _isOrbitMode = val),
                              selectedColor: Colors.blue.shade100,
                              labelStyle: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_draggingPieceName != null && _dragStart != null)
                Positioned(
                  left: _dragStart!.dx + 12,
                  top: _dragStart!.dy - 32,
                  child: Material(
                    elevation: 6,
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.blue.withValues(alpha: 0.85),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.open_with, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            _draggingPieceName!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Offset _screenToWorld(Offset s, DesignController ctrl) {
    return Offset(
      s.dx - 400,
      s.dy - 300,
    );
  }

  bool _hitTestRotateHandle(Offset world, DesignPiece p) {
    // مقبض التدوير العلوي
    final cx = p.x + p.width / 2;
    final cy = p.y - 35.0;
    const radius = 20.0;
    return (world.dx - cx).abs() <= radius && (world.dy - cy).abs() <= radius;
  }

  String? _hitTestHandles(Offset world, DesignPiece p) {
    const handleHitRadius = 25.0;
    final tl = Offset(p.x, p.y);
    final tr = Offset(p.x + p.width, p.y);
    final bl = Offset(p.x, p.y + p.height);
    final br = Offset(p.x + p.width, p.y + p.height);

    bool check(Offset h) {
      return (world.dx >= h.dx - handleHitRadius &&
          world.dx <= h.dx + handleHitRadius &&
          world.dy >= h.dy - handleHitRadius &&
          world.dy <= h.dy + handleHitRadius);
    }

    if (check(tl)) return 'TL';
    if (check(tr)) return 'TR';
    if (check(bl)) return 'BL';
    if (check(br)) return 'BR';
    return null;
  }

  DesignPiece? _hitTest(Offset world, List<DesignPiece> pieces) {
    for (var i = pieces.length - 1; i >= 0; i--) {
      final p = pieces[i];
      if (world.dx >= p.x &&
          world.dx <= p.x + p.width &&
          world.dy >= p.y &&
          world.dy <= p.y + p.height) {
        return p;
      }
    }
    return null;
  }
}

class _CanvasPainter extends CustomPainter {
  final List<DesignPiece> pieces;
  final int? selectedId;
  final bool showGrid;
  final double zoom;
  final int? draggingPieceId;

  _CanvasPainter({
    required this.pieces,
    required this.selectedId,
    required this.showGrid,
    required this.zoom,
    this.draggingPieceId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerOffset = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.translate(centerOffset.dx, centerOffset.dy);

    // شبكة القياس
    if (showGrid) {
      final gridPaint = Paint()
        ..color = Colors.grey.shade300
        ..strokeWidth = 0.5 / zoom;
      const step = 50.0;
      for (double x = -1000; x <= 1000; x += step) {
        canvas.drawLine(Offset(x, -1000), Offset(x, 1000), gridPaint);
      }
      for (double y = -1000; y <= 1000; y += step) {
        canvas.drawLine(Offset(-1000, y), Offset(1000, y), gridPaint);
      }
    }

    // محاور الإسناد
    final axisPaint = Paint()
      ..color = Colors.blueGrey.shade200
      ..strokeWidth = 1.0;
    canvas.drawLine(const Offset(-1000, 0), const Offset(1000, 0), axisPaint);
    canvas.drawLine(const Offset(0, -1000), const Offset(0, 1000), axisPaint);

    // القطع والهياكل والزجاج
    for (final p in pieces) {
      final isDragging = p.id == draggingPieceId;

      canvas.save();
      final cx = p.x + p.width / 2;
      final cy = p.y + p.height / 2;
      canvas.translate(cx, cy);
      canvas.rotate(p.rotation);
      canvas.translate(-cx, -cy);

      final rect = Rect.fromLTWH(p.x, p.y, p.width, p.height);
      final fill = Paint()
        ..color = _hexToColor(p.colorHex)
            .withValues(alpha: isDragging ? 0.6 : 1.0);
      canvas.drawRect(rect, fill);
      canvas.drawRect(
          rect,
          Paint()
            ..color = isDragging ? Colors.blue : Colors.black54
            ..style = PaintingStyle.stroke
            ..strokeWidth = (isDragging ? 2.5 : 1));

      // اسم القطعة والأبعاد
      final widthCm = (p.width / 10).toStringAsFixed(1);
      final heightCm = (p.height / 10).toStringAsFixed(1);
      final labelText = '${p.name}\n$widthCm × $heightCm سم';

      final tp = TextPainter(
        text: TextSpan(
          text: labelText,
          style: TextStyle(
            color: isDragging ? Colors.blue.shade900 : Colors.black87,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            backgroundColor: Colors.white.withValues(alpha: 0.85),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout(maxWidth: p.width);
      tp.paint(canvas, Offset(p.x + 4, p.y + 4));

      // قياس العرض العلوي
      final widthTp = TextPainter(
        text: TextSpan(
          text: '$widthCm سم',
          style: TextStyle(
            color: Colors.blue.shade800,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            backgroundColor: Colors.white.withValues(alpha: 0.9),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      widthTp.paint(canvas, Offset(p.x + (p.width / 2) - (widthTp.width / 2), p.y - 18));

      // قياس الارتفاع الجانبي
      final heightTp = TextPainter(
        text: TextSpan(
          text: '$heightCm سم',
          style: TextStyle(
            color: Colors.blue.shade800,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            backgroundColor: Colors.white.withValues(alpha: 0.9),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      heightTp.paint(canvas, Offset(p.x - 35, p.y + (p.height / 2) - (heightTp.height / 2)));

      if (p.id == selectedId) {
        final borderPaint = Paint()
          ..color = Colors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawRect(rect.inflate(3), borderPaint);

        // حواف التكبير/التصغير (Resize Handles)
        final handlePaint = Paint()
          ..color = Colors.blue
          ..style = PaintingStyle.fill;
        const hs = 10.0;

        canvas.drawRect(Rect.fromLTWH(p.x - hs / 2, p.y - hs / 2, hs, hs), handlePaint);
        canvas.drawRect(Rect.fromLTWH(p.x + p.width - hs / 2, p.y - hs / 2, hs, hs), handlePaint);
        canvas.drawRect(Rect.fromLTWH(p.x - hs / 2, p.y + p.height - hs / 2, hs, hs), handlePaint);
        canvas.drawRect(Rect.fromLTWH(p.x + p.width - hs / 2, p.y + p.height - hs / 2, hs, hs), handlePaint);

        // مقبض التدوير (Rotation Handle العلوي باللون الأخضر)
        final rotLinePaint = Paint()
          ..color = Colors.green
          ..strokeWidth = 2.0;
        final rotHandlePaint = Paint()
          ..color = Colors.green
          ..style = PaintingStyle.fill;

        final topCenter = Offset(p.x + p.width / 2, p.y);
        final rotCenter = Offset(p.x + p.width / 2, p.y - 35.0);

        canvas.drawLine(topCenter, rotCenter, rotLinePaint);
        canvas.drawCircle(rotCenter, 10.0, rotHandlePaint);

        // أيقونة التدوير داخل المقبض
        final rotIconTp = TextPainter(
          text: const TextSpan(
            text: '↻',
            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        rotIconTp.paint(canvas, rotCenter - Offset(rotIconTp.width / 2, rotIconTp.height / 2));
      }

      canvas.restore();
    }

    canvas.restore();
  }

  Color _hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter old) =>
      old.pieces != pieces ||
          old.selectedId != selectedId ||
          old.showGrid != showGrid ||
          old.zoom != zoom ||
          old.draggingPieceId != draggingPieceId;
}
