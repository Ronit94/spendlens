import 'dart:math';
import 'package:drift/drift.dart';

/// Represents the type of a financial transaction.
enum TransactionType {
  debit,
  credit,
  refund,
  transfer;

  String get label {
    switch (this) {
      case TransactionType.debit:
        return 'Debit';
      case TransactionType.credit:
        return 'Credit';
      case TransactionType.refund:
        return 'Refund';
      case TransactionType.transfer:
        return 'Transfer';
    }
  }
}

/// Generates a standard RFC 4122 version 4 UUID.
String generateUuidV4() {
  final random = Random.secure();
  final values = List<int>.generate(16, (_) => random.nextInt(256));
  values[6] = (values[6] & 0x0f) | 0x40; // Version 4
  values[8] = (values[8] & 0x3f) | 0x80; // Variant RFC 4122

  String hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  return '${hex(values.sublist(0, 4))}-${hex(values.sublist(4, 6))}-${hex(values.sublist(6, 8))}-${hex(values.sublist(8, 10))}-${hex(values.sublist(10, 16))}';
}

/// Drift table representing financial transactions in SpendLens.
@DataClassName('Transaction')
class Transactions extends Table {
  /// Unique transaction identifier (UUID v4 default if not explicitly provided)
  TextColumn get id => text().clientDefault(() => generateUuidV4())();

  /// Local account nickname or identifier
  TextColumn get accountId => text()();

  /// Transaction date
  DateTimeColumn get transactionDate => dateTime()();

  /// Original transaction description
  TextColumn get description => text()();

  /// Normalised merchant name
  TextColumn get merchant => text().nullable()();

  /// Monetary amount stored as an integer in paise (1 INR = 100 paise)
  IntColumn get amountPaise => integer()();

  /// Currency code, INR initially
  TextColumn get currency => text().withDefault(const Constant('INR'))();

  /// Transaction type: debit, credit, refund or transfer
  TextColumn get transactionType => textEnum<TransactionType>()();

  /// Assigned spending category
  TextColumn get categoryId => text().nullable()();

  /// Confidence of automatic categorisation (e.g. 0.0 to 1.0)
  RealColumn get categoryConfidence => real().nullable()();

  /// Import batch that created the record
  TextColumn get importId => text().nullable()();

  /// Whether the user manually corrected it
  BoolColumn get userCorrected =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
