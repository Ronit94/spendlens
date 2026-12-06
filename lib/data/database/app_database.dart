import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables/transactions.dart';
import 'tables/users.dart';

export 'tables/transactions.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Transactions, Users])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(users);
    },
  );

  Future<void> saveUser({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    await into(users).insertOnConflictUpdate(
      UsersCompanion.insert(
        id: id,
        email: email,
        displayName: Value(displayName),
        photoUrl: Value(photoUrl),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<User?> getSavedUser() => select(users).getSingleOrNull();

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'spendlens_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  // --- Transaction Queries & Helpers ---

  /// Retrieves all transactions ordered by transaction date descending
  Future<List<Transaction>> getAllTransactions() => (select(
    transactions,
  )..orderBy([(t) => OrderingTerm.desc(t.transactionDate)])).get();

  /// Watches all transactions ordered by transaction date descending
  Stream<List<Transaction>> watchAllTransactions() => (select(
    transactions,
  )..orderBy([(t) => OrderingTerm.desc(t.transactionDate)])).watch();

  /// Retrieves transactions filtered by accountId
  Future<List<Transaction>> getTransactionsByAccount(String accountId) =>
      (select(transactions)
            ..where((t) => t.accountId.equals(accountId))
            ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]))
          .get();

  /// Retrieves a single transaction by its unique ID
  Future<Transaction?> getTransactionById(String id) =>
      (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Inserts a new transaction record
  Future<int> insertTransaction(TransactionsCompanion entry) =>
      into(transactions).insert(entry);

  /// Inserts multiple transaction records in a batch (e.g. from an import batch)
  Future<void> insertTransactionsBatch(List<TransactionsCompanion> entries) =>
      batch((b) {
        b.insertAll(transactions, entries);
      });

  /// Updates an existing transaction
  Future<bool> updateTransaction(TransactionsCompanion entry) =>
      update(transactions).replace(entry);

  /// Deletes a transaction by its unique ID
  Future<int> deleteTransaction(String id) =>
      (delete(transactions)..where((t) => t.id.equals(id))).go();
}

/// Helper extension on the generated [Transaction] data class
extension TransactionModelX on Transaction {
  /// Converts paise to rupees as a double (e.g., 10050 paise -> ₹100.50)
  double get amountRupees => amountPaise / 100.0;

  /// Returns a user-friendly formatted amount string with currency symbol
  String get formattedAmount {
    final formatted = (amountPaise / 100.0).toStringAsFixed(2);
    return currency == 'INR' ? '₹$formatted' : '$currency $formatted';
  }
}

/// Riverpod provider for the singleton [AppDatabase] instance.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});
