/// Generic CRUD contract shared by the entity repositories.
///
/// [watchAll] emits the current list immediately and again after every change,
/// so ViewModels always see fresh data (the Drift implementation will use
/// Drift's reactive queries for the same contract).
abstract interface class CrudRepository<T> {
  Stream<List<T>> watchAll();
  Future<List<T>> getAll();

  /// Returns the saved item with its assigned id.
  Future<T> add(T item);
  Future<void> update(T item);
  Future<void> delete(int id);
}
