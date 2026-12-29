import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sql;

/// Helper SQLite lokal (Modul 11 - Data Storage Bagian I).
///
/// Tabel `items` menyimpan catatan lokal milik akun yang sedang masuk.
/// Kolom `ownerUid` diisi UID Firebase Auth agar data tiap akun terpisah.
class SQLHelper {
  static const String databaseName = 'mypeken_local.db';
  static const String itemsTable = 'items';

  /// Diisi hanya saat pengujian (mis. path database sementara).
  static String? databasePathOverride;

  // Membuat tabel
  static Future<void> createTables(sql.Database database) async {
    await database.execute('''
CREATE TABLE $itemsTable(
id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
title TEXT,
description TEXT,
createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
ownerUid TEXT NOT NULL DEFAULT ''
)
''');
  }

  // Membuka database (atau membuat jika belum ada)
  static Future<sql.Database> db() async {
    final path =
        databasePathOverride ?? join(await sql.getDatabasesPath(), databaseName);
    return sql.openDatabase(
      path,
      version: 1,
      onCreate: (sql.Database database, int version) async {
        await createTables(database);
      },
    );
  }

  // Create
  static Future<int> createItem(
    String title,
    String? description, {
    String ownerUid = '',
  }) async {
    final db = await SQLHelper.db();
    final data = {
      'title': title,
      'description': description,
      'ownerUid': ownerUid,
    };
    return await db.insert(
      itemsTable,
      data,
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  // Read - semua data milik satu akun
  static Future<List<Map<String, dynamic>>> getItems({
    String ownerUid = '',
  }) async {
    final db = await SQLHelper.db();
    return db.query(
      itemsTable,
      where: 'ownerUid = ?',
      whereArgs: [ownerUid],
      orderBy: 'id',
    );
  }

  // Read - satu data berdasarkan ID
  static Future<List<Map<String, dynamic>>> getItem(
    int id, {
    String ownerUid = '',
  }) async {
    final db = await SQLHelper.db();
    return db.query(
      itemsTable,
      where: 'id = ? AND ownerUid = ?',
      whereArgs: [id, ownerUid],
      limit: 1,
    );
  }

  // Update
  static Future<int> updateItem(
    int id,
    String title,
    String? description, {
    String ownerUid = '',
  }) async {
    final db = await SQLHelper.db();
    final data = {
      'title': title,
      'description': description,
      'createdAt': DateTime.now().toString(),
    };
    return await db.update(
      itemsTable,
      data,
      where: 'id = ? AND ownerUid = ?',
      whereArgs: [id, ownerUid],
    );
  }

  // Delete
  static Future<void> deleteItem(int id, {String ownerUid = ''}) async {
    final db = await SQLHelper.db();
    try {
      await db.delete(
        itemsTable,
        where: 'id = ? AND ownerUid = ?',
        whereArgs: [id, ownerUid],
      );
    } catch (err) {
      debugPrint('Error menghapus item: $err');
    }
  }
}
