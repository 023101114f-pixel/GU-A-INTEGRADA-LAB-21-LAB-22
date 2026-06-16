// ============================================================================
//  core/database/app_database.dart
// ============================================================================

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/favorites_dao.dart';
import 'daos/sync_queue_dao.dart';
import 'tables/app_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Products,
    Favorites,
    SyncQueue,
  ],
  daos: [
    FavoritesDao,
    SyncQueueDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor para tests: permite inyectar cualquier QueryExecutor,
  /// típicamente NativeDatabase.memory() para tests rápidos en RAM
  /// sin tocar el archivo real de la app.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();

    final file = File(
      p.join(dir.path, 'app.db'),
    );

    return NativeDatabase(file);
  });
}
