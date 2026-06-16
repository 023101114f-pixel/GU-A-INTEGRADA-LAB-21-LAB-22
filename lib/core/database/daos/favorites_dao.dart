import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_tables.dart';

part 'favorites_dao.g.dart';

@DriftAccessor(tables: [Favorites])
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.db);

  /// Agrega un producto a favoritos. Si ya existe (mismo productId),
  /// lo reemplaza en lugar de fallar por choque de primary key.
  ///
  /// Nota: `productId` se envuelve en Value(...) porque al ser la
  /// primary key de tipo INTEGER, Drift la trata como alias del rowid
  /// de SQLite y la vuelve opcional en el constructor .insert().
  Future<int> addFavorite({
    required int productId,
    required String productName,
  }) {
    return into(favorites).insert(
      FavoritesCompanion.insert(
        productId: Value(productId),
        productName: productName,
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<int> removeFavorite(int productId) {
    return (delete(favorites)..where((tbl) => tbl.productId.equals(productId)))
        .go();
  }

  Future<bool> isFavorite(int productId) async {
    final result = await (select(favorites)
          ..where((tbl) => tbl.productId.equals(productId)))
        .getSingleOrNull();

    return result != null;
  }

  Future<List<Favorite>> getAllFavorites() {
    return select(favorites).get();
  }
}
