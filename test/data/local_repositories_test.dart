// Tests for the Drift repositories, using an in-memory SQLite database.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/repositories/local_repositories.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';


void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  group('envelopes', () {
    test('a new database contains the two default envelopes', () async {
      // Act
      final envelopes = await LocalEnvelopeRepository(database).getAll();

      // Assert
      expect(envelopes.map((e) => e.name), ['Dana Insiden', 'Dana PHK']);
      expect(
        envelopes.map((e) => e.kind),
        [EnvelopeKind.incidentFund, EnvelopeKind.incomeLossFund],
      );
    });

    test('add, update and delete change the stored list', () async {
      // Arrange
      final repository = LocalEnvelopeRepository(database);

      // Act
      final added = await repository.add(
        const Envelope(name: 'Makan', kind: EnvelopeKind.general, sortOrder: 2),
      );
      await repository.update(added.copyWith(name: 'Makanan', isArchived: true));
      final afterUpdate = (await repository.getAll()).last;
      await repository.delete(added.id);
      final afterDelete = await repository.getAll();

      // Assert
      expect(added.id, greaterThan(0));
      expect(afterUpdate.name, 'Makanan');
      expect(afterUpdate.isArchived, isTrue);
      expect(afterDelete.map((e) => e.id), isNot(contains(added.id)));
    });

    test('updating an envelope that does not exist fails', () {
      // Act
      final update = LocalEnvelopeRepository(database).update(
        const Envelope(id: 99, name: 'Makan', kind: EnvelopeKind.general),
      );

      // Assert
      expect(update, throwsStateError);
    });

    test('an envelope that has transactions cannot be deleted', () async {
      // Arrange
      final repository = LocalEnvelopeRepository(database);
      final envelope = (await repository.getAll()).first;
      await LocalTransactionRepository(database).add(
        Transaction(
          type: TransactionType.allocation,
          amount: 50000,
          toEnvelopeId: envelope.id,
          occurredAt: DateTime.utc(2026, 12, 22),
        ),
      );

      // Act
      final delete = repository.delete(envelope.id);

      // Assert
      await expectLater(delete, throwsA(isA<SqliteException>()));
      expect(await repository.getAll(), hasLength(2));
    });
  });

  test('a transaction keeps every field, with its time in UTC', () async {
    // Arrange
    final envelopes = await LocalEnvelopeRepository(database).getAll();
    final debt = await LocalDebtRepository(database).add(
      const Debt(
        name: 'Paylater HP',
        category: DebtCategory.consumer,
        remainingPrincipal: 900000,
        monthlyInstallment: 300000,
      ),
    );
    final repository = LocalTransactionRepository(database);

    // Act
    await repository.add(
      Transaction(
        type: TransactionType.transfer,
        amount: 100000,
        fromEnvelopeId: envelopes[0].id,
        toEnvelopeId: envelopes[1].id,
        debtId: debt.id,
        note: 'Pindah jatah',
        occurredAt: DateTime.utc(2026, 12, 22, 8, 30),
        inputSource: InputSource.ruleParser,
      ),
    );
    final saved = (await repository.getAll()).single;

    // Assert
    expect(saved.type, TransactionType.transfer);
    expect(saved.amount, 100000);
    expect(saved.fromEnvelopeId, envelopes[0].id);
    expect(saved.toEnvelopeId, envelopes[1].id);
    expect(saved.debtId, debt.id);
    expect(saved.note, 'Pindah jatah');
    expect(saved.occurredAt, DateTime.utc(2026, 12, 22, 8, 30));
    expect(saved.occurredAt.isUtc, isTrue);
    expect(saved.inputSource, InputSource.ruleParser);
  });

  group('debt payments', () {
    late int envelopeId;
    late int debtId;

    setUp(() async {
      envelopeId = (await LocalEnvelopeRepository(database).getAll()).first.id;
      final debt = await LocalDebtRepository(database).add(
        const Debt(
          name: 'Paylater HP',
          category: DebtCategory.consumer,
          remainingPrincipal: 900000,
          monthlyInstallment: 300000,
        ),
      );
      debtId = debt.id;
    });

    Transaction payment({int? debt, int principal = 250000}) => Transaction(
          type: TransactionType.expense,
          amount: 300000,
          fromEnvelopeId: envelopeId,
          debtId: debt ?? debtId,
          principalAmount: principal,
          occurredAt: DateTime.utc(2026, 12, 22),
        );

    Future<int> remaining() async =>
        (await LocalDebtRepository(database).getAll()).single.remainingPrincipal;

    test('add, update and delete keep the remaining principal in step', () async {
      // Arrange
      final repository = LocalTransactionRepository(database);

      // Act
      final saved = await repository.add(payment());
      final afterAdd = await remaining();
      await repository.update(saved.copyWith(principalAmount: 100000));
      final afterUpdate = await remaining();
      await repository.delete(saved.id);
      final afterDelete = await remaining();

      // Assert
      expect(afterAdd, 650000);
      expect(afterUpdate, 800000);
      expect(afterDelete, 900000);
    });

    test('a payment that cannot be saved does not change the debt', () async {
      // Arrange: envelope 99 does not exist, so the insert fails.
      final repository = LocalTransactionRepository(database);

      // Act
      final add = repository.add(payment().copyWith(fromEnvelopeId: 99));

      // Assert
      await expectLater(add, throwsA(isA<SqliteException>()));
      expect(await remaining(), 900000);
      expect(await repository.getAll(), isEmpty);
    });

    test('deleting a debt keeps its payments', () async {
      // Arrange
      final repository = LocalTransactionRepository(database);
      await repository.add(payment());

      // Act
      await LocalDebtRepository(database).delete(debtId);

      // Assert
      final saved = (await repository.getAll()).single;
      expect(saved.debtId, isNull);
      expect(saved.amount, 300000);
    });
  });

  test('a debt keeps its due date, and null stays null', () async {
    // Arrange
    final repository = LocalDebtRepository(database);
    Debt debt(DateTime? dueDate) => Debt(
          name: 'Motor',
          category: DebtCategory.productive,
          remainingPrincipal: 5000000,
          monthlyInstallment: 500000,
          dueDate: dueDate,
        );

    // Act
    await repository.add(debt(DateTime(2027, 1, 5)));
    await repository.add(debt(null));
    final saved = await repository.getAll();

    // Assert
    expect(saved[0].dueDate, DateTime(2027, 1, 5));
    expect(saved[0].category, DebtCategory.productive);
    expect(saved[1].dueDate, isNull);
  });

  test('watchAll emits the current list and again after a change', () async {
    // Arrange
    final repository = LocalRiskItemRepository(database);
    final names =
        repository.watchAll().map((items) => items.map((i) => i.name).toList());

    // Assert (registered first, because the stream emits while acting)
    final expectation = expectLater(
      names,
      emitsInOrder([
        <String>[],
        ['Servis motor'],
      ]),
    );

    // Act
    await pumpEventQueue();
    await repository.add(const RiskItem(name: 'Servis motor', estimatedCost: 800000));
    await expectation;
  });

  group('profile', () {
    UserProfile profile({String name = 'Raka', Gender? gender = Gender.male}) =>
        UserProfile(
          name: name,
          birthDate: DateTime(2000, 1, 15),
          gender: gender,
          conditions: const {
            ProfileCondition.freelancer,
            ProfileCondition.hasDependents,
          },
          essentialMonthlyExpense: 3000000,
          coverageMonths: 6,
        );

    test('is null before onboarding', () async {
      expect(await LocalProfileRepository(database).watch().first, isNull);
    });

    test('keeps every field', () async {
      // Arrange
      final repository = LocalProfileRepository(database);

      // Act
      await repository.save(profile());
      final saved = (await repository.watch().first)!;

      // Assert
      expect(saved.name, 'Raka');
      expect(saved.birthDate, DateTime(2000, 1, 15));
      expect(saved.gender, Gender.male);
      expect(saved.photoPath, isNull);
      expect(saved.conditions, {
        ProfileCondition.freelancer,
        ProfileCondition.hasDependents,
      });
      expect(saved.essentialMonthlyExpense, 3000000);
      expect(saved.coverageMonths, 6);
    });

    test('saving again replaces the single profile and can clear a field', () async {
      // Arrange
      final repository = LocalProfileRepository(database);
      await repository.save(profile());

      // Act
      await repository.save(profile(name: 'Raka P', gender: null));
      final saved = (await repository.watch().first)!;

      // Assert
      expect(saved.name, 'Raka P');
      expect(saved.gender, isNull);
    });
  });
}
