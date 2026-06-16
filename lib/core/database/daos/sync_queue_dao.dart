import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_tables.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  /// Encola una operación pendiente de sincronizar (ej: 'add_favorite').
  Future<int> enqueue({
    required String action,
    required int productId,
  }) {
    return into(syncQueue).insert(
      SyncQueueCompanion.insert(
        action: action,
        productId: productId,
      ),
    );
  }

  /// Como la tabla no tiene columna `status`, todas las filas presentes
  /// en la cola se consideran "pendientes" por definición.
  Future<List<SyncQueueData>> getPending() {
    return select(syncQueue).get();
  }

  /// "Marcar como hecho" = ya se sincronizó, así que sale de la cola.
  Future<int> markDone(int id) {
    return (delete(syncQueue)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<int> clearAll() {
    return delete(syncQueue).go();
  }
}
