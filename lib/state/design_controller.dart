import 'package:flutter/material.dart';
import '../models/design_piece.dart';

class DesignController extends ChangeNotifier {
  List<DesignPiece> _pieces = [];
  DesignPiece? _selectedPiece;
  bool _showGrid = true;
  double _zoom = 1.0;
  Offset _pan = Offset.zero;
  double _rotationX = 0.0;
  double _rotationY = 0.0;

  List<DesignPiece> get pieces => List.unmodifiable(_pieces);
  DesignPiece? get selectedPiece => _selectedPiece;
  int? get selectedPieceId => _selectedPiece?.id;
  bool get showGrid => _showGrid;
  double get zoom => _zoom;
  Offset get pan => _pan;
  double get rotationX => _rotationX;
  double get rotationY => _rotationY;

  void toggleGrid() {
    _showGrid = !_showGrid;
    notifyListeners();
  }

  void setZoom(double value) {
    _zoom = value.clamp(0.2, 5.0);
    notifyListeners();
  }

  void setPan(Offset value) {
    _pan = value;
    notifyListeners();
  }

  void setRotation(double rx, double ry) {
    _rotationX = rx;
    _rotationY = ry;
    notifyListeners();
  }

  void rotate(double dx, double dy) {
    _rotationY += dx * 0.015;
    _rotationX -= dy * 0.015;
    notifyListeners();
  }

  void resetView() {
    _zoom = 1.0;
    _pan = Offset.zero;
    _rotationX = 0.0;
    _rotationY = 0.0;
    notifyListeners();
  }

  void loadPieces(List<DesignPiece> list) {
    _pieces = List.from(list);
    _selectedPiece = null;
    notifyListeners();
  }

  void addPiece(DesignPiece piece) {
    _pieces.add(piece);
    _selectedPiece = piece;
    notifyListeners();
  }

  void updatePiece(DesignPiece piece) {
    final index = _pieces.indexWhere(
        (p) => (p.id != null && p.id == piece.id) || (p.name == piece.name && p.x == piece.x && p.y == piece.y));
    if (index != -1) {
      _pieces[index] = piece;
      if (_selectedPiece?.id == piece.id) {
        _selectedPiece = piece;
      }
      notifyListeners();
    }
  }

  void selectPiece(dynamic pieceOrId) {
    if (pieceOrId == null) {
      _selectedPiece = null;
    } else if (pieceOrId is int) {
      final found = _pieces.where((p) => p.id == pieceOrId);
      _selectedPiece = found.isNotEmpty ? found.first : null;
    } else if (pieceOrId is DesignPiece) {
      _selectedPiece = pieceOrId;
    }
    notifyListeners();
  }

  void removePiece(dynamic pieceOrId) {
    if (pieceOrId is int) {
      _pieces.removeWhere((p) => p.id == pieceOrId);
      if (_selectedPiece?.id == pieceOrId) {
        _selectedPiece = null;
      }
    } else if (pieceOrId is DesignPiece) {
      _pieces.removeWhere((p) => p == pieceOrId || (p.id != null && p.id == pieceOrId.id));
      if (_selectedPiece == pieceOrId || _selectedPiece?.id == pieceOrId.id) {
        _selectedPiece = null;
      }
    }
    notifyListeners();
  }

  void clear() {
    _pieces.clear();
    _selectedPiece = null;
    _zoom = 1.0;
    _pan = Offset.zero;
    notifyListeners();
  }
}
