import 'package:sakuquest/data/repositories/crud_repository.dart';
import 'package:sakuquest/domain/models/transaction.dart';

/// Besides CRUD, this repository keeps debts in step with their payments: a
/// transaction with a `debtId` lowers the remaining principal of that debt by
/// its `principalAmount`, and deleting the transaction restores it.
abstract interface class TransactionRepository implements CrudRepository<Transaction> {}
