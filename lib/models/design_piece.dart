import 'dart:convert';

enum PieceType {
  glass,
  profile,
  panel,
  screen,
  accessory,
}

class DesignPiece {
  final int? id;
  final int projectId;
  final PieceType type;
  final String name;
  final String? catalogCode;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final int quantity;
  final String colorHex;
  final double? thicknessMm;
  final double? cutAngleStart;
  final double? cutAngleEnd;
  final bool locked;
  final Map<String, dynamic> extra;

  DesignPiece({
    this.id,
    required this.projectId,
    required this.type,
    required this.name,
    this.catalogCode,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0,
    this.quantity = 1,
    this.colorHex = '#90CAF9',
    this.thicknessMm,
    this.cutAngleStart,
    this.cutAngleEnd,
    this.locked = false,
    Map<String, dynamic>? extra,
  }) : extra = extra ?? {};

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'project_id': projectId,
    'type': type.index,
    'name': name,
    'catalog_code': catalogCode,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'quantity': quantity,
    'color_hex': colorHex,
    'thickness_mm': thicknessMm,
    'cut_angle_start': cutAngleStart,
    'cut_angle_end': cutAngleEnd,
    'locked': locked ? 1 : 0,
    'extra': jsonEncode(extra),
  };

  factory DesignPiece.fromMap(Map<String, dynamic> map) => DesignPiece(
    id: map['id'] as int?,
    projectId: map['project_id'] as int,
    type: PieceType.values[map['type'] as int],
    name: map['name'] as String,
    catalogCode: map['catalog_code'] as String?,
    x: (map['x'] as num).toDouble(),
    y: (map['y'] as num).toDouble(),
    width: (map['width'] as num).toDouble(),
    height: (map['height'] as num).toDouble(),
    rotation: (map['rotation'] as num?)?.toDouble() ?? 0,
    quantity: map['quantity'] as int? ?? 1,
    colorHex: map['color_hex'] as String? ?? '#90CAF9',
    thicknessMm: (map['thickness_mm'] as num?)?.toDouble(),
    cutAngleStart: (map['cut_angle_start'] as num?)?.toDouble(),
    cutAngleEnd: (map['cut_angle_end'] as num?)?.toDouble(),
    locked: (map['locked'] as int? ?? 0) == 1,
    extra: map['extra'] != null
        ? (jsonDecode(map['extra'] as String) as Map<String, dynamic>)
        : {},
  );

  DesignPiece copyWith({
    int? id,
    int? projectId,
    PieceType? type,
    String? name,
    String? catalogCode,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    int? quantity,
    String? colorHex,
    double? thicknessMm,
    double? cutAngleStart,
    double? cutAngleEnd,
    bool? locked,
    Map<String, dynamic>? extra,
  }) =>
      DesignPiece(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        type: type ?? this.type,
        name: name ?? this.name,
        catalogCode: catalogCode ?? this.catalogCode,
        x: x ?? this.x,
        y: y ?? this.y,
        width: width ?? this.width,
        height: height ?? this.height,
        rotation: rotation ?? this.rotation,
        quantity: quantity ?? this.quantity,
        colorHex: colorHex ?? this.colorHex,
        thicknessMm: thicknessMm ?? this.thicknessMm,
        cutAngleStart: cutAngleStart ?? this.cutAngleStart,
        cutAngleEnd: cutAngleEnd ?? this.cutAngleEnd,
        locked: locked ?? this.locked,
        extra: extra ?? this.extra,
      );
}