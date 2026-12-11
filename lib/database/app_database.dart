import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/project.dart';
import '../models/design_piece.dart';

class AppDatabase {
  static Database? _db;
  bool _isInMemory = false;
  final List<Project> _memProjects = [];
  final List<DesignPiece> _memPieces = [];
  int _memProjectIdCounter = 1;
  int _memPieceIdCounter = 1;

  Future<void> init() async {
    if (kIsWeb) {
      _isInMemory = true;
      return;
    }
    try {
      final dbDir = await getDatabasesPath();
      final path = join(dbDir, 'aluminum_designer.db');
      _db = await openDatabase(
        path,
        version: 1,
        onCreate: (db, v) async {
          await db.execute('''
            CREATE TABLE projects (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              preview_path TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE design_pieces (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              project_id INTEGER NOT NULL,
              type INTEGER NOT NULL,
              name TEXT NOT NULL,
              catalog_code TEXT,
              x REAL NOT NULL,
              y REAL NOT NULL,
              width REAL NOT NULL,
              height REAL NOT NULL,
              rotation REAL NOT NULL DEFAULT 0,
              quantity INTEGER NOT NULL DEFAULT 1,
              color_hex TEXT NOT NULL,
              thickness_mm REAL,
              cut_angle_start REAL,
              cut_angle_end REAL,
              locked INTEGER NOT NULL DEFAULT 0,
              extra TEXT,
              FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
            )
          ''');
        },
      );
    } catch (e) {
      _isInMemory = true;
    }
  }

  // ----- Projects -----
  Future<int> insertProject(Project p) async {
    if (_isInMemory || _db == null) {
      final id = _memProjectIdCounter++;
      final newProj = p.copyWith(id: id);
      _memProjects.add(newProj);
      return id;
    }
    return _db!.insert('projects', p.toMap());
  }

  Future<List<Project>> getAllProjects() async {
    if (_isInMemory || _db == null) {
      return List.unmodifiable(_memProjects);
    }
    final rows = await _db!.query('projects', orderBy: 'updated_at DESC');
    return rows.map((r) => Project.fromMap(r)).toList();
  }

  Future<int> updateProject(Project p) async {
    if (_isInMemory || _db == null) {
      final idx = _memProjects.indexWhere((proj) => proj.id == p.id);
      if (idx != -1) {
        _memProjects[idx] = p.copyWith(updatedAt: DateTime.now());
        return 1;
      }
      return 0;
    }
    return _db!.update('projects', p.copyWith(updatedAt: DateTime.now()).toMap(),
        where: 'id = ?', whereArgs: [p.id]);
  }

  Future<int> deleteProject(int id) async {
    if (_isInMemory || _db == null) {
      _memPieces.removeWhere((piece) => piece.projectId == id);
      _memProjects.removeWhere((proj) => proj.id == id);
      return 1;
    }
    await _db!.delete('design_pieces', where: 'project_id = ?', whereArgs: [id]);
    return _db!.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  // ----- Design Pieces -----
  Future<int> insertPiece(DesignPiece p) async {
    if (_isInMemory || _db == null) {
      final id = p.id ?? _memPieceIdCounter++;
      final newPiece = p.copyWith(id: id);
      _memPieces.add(newPiece);
      return id;
    }
    return _db!.insert('design_pieces', p.toMap());
  }

  Future<List<DesignPiece>> getPiecesForProject(int projectId) async {
    if (_isInMemory || _db == null) {
      return _memPieces.where((p) => p.projectId == projectId).toList();
    }
    final rows = await _db!.query('design_pieces',
        where: 'project_id = ?', whereArgs: [projectId]);
    return rows.map((r) => DesignPiece.fromMap(r)).toList();
  }

  Future<int> updatePiece(DesignPiece p) async {
    if (_isInMemory || _db == null) {
      final idx = _memPieces.indexWhere((piece) => piece.id == p.id);
      if (idx != -1) {
        _memPieces[idx] = p;
        return 1;
      }
      return 0;
    }
    return _db!.update('design_pieces', p.toMap(),
        where: 'id = ?', whereArgs: [p.id]);
  }

  Future<int> deletePiece(int id) async {
    if (_isInMemory || _db == null) {
      _memPieces.removeWhere((p) => p.id == id);
      return 1;
    }
    return _db!.delete('design_pieces', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deletePiecesForProject(int projectId) async {
    if (_isInMemory || _db == null) {
      _memPieces.removeWhere((p) => p.projectId == projectId);
      return 1;
    }
    return _db!.delete('design_pieces',
        where: 'project_id = ?', whereArgs: [projectId]);
  }
}
