import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_my_peken/core/services/sql_helper.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('mypeken_sqlite_test');
    SQLHelper.databasePathOverride = p.join(tempDir.path, 'mypeken_test.db');
  });

  tearDown(() async {
    final path = SQLHelper.databasePathOverride;
    if (path != null) {
      await databaseFactory.deleteDatabase(path);
    }
    SQLHelper.databasePathOverride = null;
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('createItem & getItems memisahkan data per ownerUid', () async {
    final idA = await SQLHelper.createItem(
      'Belanja Pasar',
      'Telur & sayur',
      ownerUid: 'uid-a',
    );
    final idB = await SQLHelper.createItem('Catatan B', null, ownerUid: 'uid-b');
    expect(idA, greaterThan(0));
    expect(idB, greaterThan(0));

    final itemsA = await SQLHelper.getItems(ownerUid: 'uid-a');
    expect(itemsA, hasLength(1));
    expect(itemsA.first['title'], 'Belanja Pasar');
    expect(itemsA.first['description'], 'Telur & sayur');
    expect(itemsA.first['ownerUid'], 'uid-a');
    expect(itemsA.first['createdAt'], isNotNull);

    final itemsB = await SQLHelper.getItems(ownerUid: 'uid-b');
    expect(itemsB, hasLength(1));
    expect(itemsB.first['id'], idB);
  });

  test('getItem, updateItem, deleteItem hanya berlaku untuk pemilik', () async {
    final id = await SQLHelper.createItem(
      'Judul Awal',
      'Deskripsi awal',
      ownerUid: 'uid-a',
    );

    final one = await SQLHelper.getItem(id, ownerUid: 'uid-a');
    expect(one, hasLength(1));
    expect(one.first['id'], id);
    expect(await SQLHelper.getItem(id, ownerUid: 'uid-b'), isEmpty);

    expect(
      await SQLHelper.updateItem(
        id,
        'Judul Baru',
        'Deskripsi baru',
        ownerUid: 'uid-b',
      ),
      0,
    );
    expect(
      await SQLHelper.updateItem(
        id,
        'Judul Baru',
        'Deskripsi baru',
        ownerUid: 'uid-a',
      ),
      1,
    );

    final updated = await SQLHelper.getItem(id, ownerUid: 'uid-a');
    expect(updated.first['title'], 'Judul Baru');
    expect(updated.first['description'], 'Deskripsi baru');

    await SQLHelper.deleteItem(id, ownerUid: 'uid-b');
    expect(await SQLHelper.getItem(id, ownerUid: 'uid-a'), hasLength(1));

    await SQLHelper.deleteItem(id, ownerUid: 'uid-a');
    expect(await SQLHelper.getItems(ownerUid: 'uid-a'), isEmpty);
  });
}
