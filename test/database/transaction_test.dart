import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlens/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('Transactions can be inserted and queried with all required fields',
      () async {
    final now = DateTime.now();

    await database.insertTransaction(
      TransactionsCompanion.insert(
        accountId: 'hdfc_salary_01',
        transactionDate: now,
        description: 'UPI/Swiggy/Order1234',
        merchant: const Value('Swiggy'),
        amountPaise: 42550, // ₹425.50
        currency: const Value('INR'),
        transactionType: TransactionType.debit,
        categoryId: const Value('food_and_dining'),
        categoryConfidence: const Value(0.95),
        importId: const Value('batch_2026_10_24'),
        userCorrected: const Value(false),
      ),
    );

    final transactions = await database.getAllTransactions();
    expect(transactions.length, 1);

    final tx = transactions.first;
    expect(tx.id.isNotEmpty, true);
    expect(tx.accountId, 'hdfc_salary_01');
    expect(tx.transactionDate.difference(now).inSeconds.abs() <= 1, true);
    expect(tx.description, 'UPI/Swiggy/Order1234');
    expect(tx.merchant, 'Swiggy');
    expect(tx.amountPaise, 42550);
    expect(tx.currency, 'INR');
    expect(tx.transactionType, TransactionType.debit);
    expect(tx.categoryId, 'food_and_dining');
    expect(tx.categoryConfidence, 0.95);
    expect(tx.importId, 'batch_2026_10_24');
    expect(tx.userCorrected, false);

    // Test helper extensions
    expect(tx.amountRupees, 425.50);
    expect(tx.formattedAmount, '₹425.50');
  });

  test('Supports all transaction types: debit, credit, refund, transfer',
      () async {
    final types = [
      TransactionType.debit,
      TransactionType.credit,
      TransactionType.refund,
      TransactionType.transfer,
    ];

    for (final type in types) {
      await database.insertTransaction(
        TransactionsCompanion.insert(
          accountId: 'acc_01',
          transactionDate: DateTime.now(),
          description: '${type.name} sample',
          amountPaise: 10000,
          transactionType: type,
        ),
      );
    }

    final all = await database.getAllTransactions();
    expect(all.length, 4);
    expect(all.map((t) => t.transactionType).toSet(), types.toSet());
  });
}
