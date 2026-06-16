// ============================================================================
//  test/unit/database/drift_memory_test.dart
//
//  Grupo 5: Drift in-memory (5 tests)
// ============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:artesanias_andinas/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    // NativeDatabase.memory() = SQLite en RAM, se descarta al cerrar.
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('FavoritesDao — integración con BD en memoria', () {
    test('G5-T1: addFavorite persiste en BD', () async {
      await db.favoritesDao.addFavorite(
        productId: 1,
        productName: 'Chuspa Inca',
      );

      final favorites = await db.favoritesDao.getAllFavorites();

      expect(favorites, hasLength(1));
    });

    test('G5-T2: isFavorite true después de addFavorite', () async {
      await db.favoritesDao.addFavorite(
        productId: 2,
        productName: 'Mate Burilado',
      );

      final result = await db.favoritesDao.isFavorite(2);

      expect(result, isTrue);
    });

    test('G5-T3: isFavorite false para producto no guardado', () async {
      final result = await db.favoritesDao.isFavorite(99);

      expect(result, isFalse);
    });
  });

  group('SyncQueueDao — cola de sincronización offline', () {
    test('G5-T4: enqueue guarda la operación en la cola', () async {
      await db.syncQueueDao.enqueue(
        action: 'add_favorite',
        productId: 1,
      );

      final pending = await db.syncQueueDao.getPending();

      expect(pending, hasLength(1));
      expect(pending.first.action, 'add_favorite');
    });

    test('G5-T5: markDone elimina la operación de la cola', () async {
      await db.syncQueueDao.enqueue(
        action: 'remove_favorite',
        productId: 1,
      );

      final pending = await db.syncQueueDao.getPending();

      await db.syncQueueDao.markDone(pending.first.id);

      final stillPending = await db.syncQueueDao.getPending();

      expect(stillPending, isEmpty);
    });
  });
}
