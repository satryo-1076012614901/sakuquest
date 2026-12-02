import 'dart:async';

import 'package:sakuquest/data/repositories/crud_repository.dart';

/// In-memory implementation used until the encrypted Drift database is ready.
/// Data is lost when the app is closed.
abstract class InMemoryCrudRepository<T> implements CrudRepository<T> {
  final Map<int, T> _items = <int, T>{};
  final StreamController<List<T>> _changes =
      StreamController<List<T>>.broadcast();
  int _nextId = 1;

  int idOf(T item);
  T withId(T item, int id);

  List<T> get _snapshot => List<T>.unmodifiable(_items.values);

  /// Adds initial data synchronously (used for default envelopes).
  void seed(Iterable<T> items) {
    for (final item in items) {
      final saved = withId(item, _nextId++);
      _items[idOf(saved)] = saved;
    }
  }

  @override
  Stream<List<T>> watchAll() async* {
    yield _snapshot;
    yield* _changes.stream;
  }

  @override
  Future<List<T>> getAll() async => _snapshot;

  @override
  Future<T> add(T item) async {
    final saved = withId(item, _nextId++);
    _items[idOf(saved)] = saved;
    _emit();
    return saved;
  }

  @override
  Future<void> update(T item) async {
    final id = idOf(item);
    if (!_items.containsKey(id)) {
      throw StateError('Item with id $id does not exist');
    }
    _items[id] = item;
    _emit();
  }

  @override
  Future<void> delete(int id) async {
    _items.remove(id);
    _emit();
  }

  void _emit() => _changes.add(_snapshot);
}
