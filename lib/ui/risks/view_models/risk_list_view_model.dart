import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/use_cases/calculate_level_target.dart';

/// ViewModel of the risk list (US-08). The total is the Level 1 target.
class RiskListViewModel extends ChangeNotifier {
  RiskListViewModel({
    required RiskItemRepository riskItemRepository,
    this._calculateLevelTarget = const CalculateLevelTarget(),
  })  : _repository = riskItemRepository {
    _subscription = riskItemRepository.watchAll().listen((items) {
      _items = items;
      notifyListeners();
    });
  }

  final RiskItemRepository _repository;
  final CalculateLevelTarget _calculateLevelTarget;
  late final StreamSubscription<List<RiskItem>> _subscription;

  List<RiskItem> _items = const [];

  List<RiskItem> get items => _items;
  int get level1Target => _calculateLevelTarget.incidentFund(_items);

  Future<void> addRisk({required String name, required int estimatedCost}) {
    return _repository.add(RiskItem(name: name, estimatedCost: estimatedCost));
  }

  Future<void> updateRisk(RiskItem item) => _repository.update(item);

  Future<void> deleteRisk(int id) => _repository.delete(id);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
