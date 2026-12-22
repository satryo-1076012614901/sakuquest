import 'package:drift/drift.dart';
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/repositories/crud_repository.dart';

/// Drift implementation of [CrudRepository]. Subclasses only describe how a
/// table row maps to the domain model [T] and back.
abstract class LocalCrudRepository<T, Tbl extends Table, Row>
    implements CrudRepository<T> {
  const LocalCrudRepository(this.database);

  final AppDatabase database;

  TableInfo<Tbl, Row> get table;
  GeneratedColumn<int> get idColumn;

  int idOf(T item);
  T withId(T item, int id);
  T toDomain(Row row);

  /// All columns except the id.
  Insertable<Row> toCompanion(T item);

  Selectable<T> get _all => (database.select(table)
        ..orderBy([(_) => OrderingTerm.asc(idColumn)]))
      .map(toDomain);

  @override
  Stream<List<T>> watchAll() => _all.watch();

  @override
  Future<List<T>> getAll() => _all.get();

  @override
  Future<T> add(T item) async =>
      withId(item, await database.into(table).insert(toCompanion(item)));

  @override
  Future<void> update(T item) async {
    final id = idOf(item);
    final changed = await (database.update(table)
          ..where((_) => idColumn.equals(id)))
        .write(toCompanion(item));
    if (changed == 0) throw StateError('Item with id $id does not exist');
  }

  @override
  Future<void> delete(int id) =>
      (database.delete(table)..where((_) => idColumn.equals(id))).go();
}
