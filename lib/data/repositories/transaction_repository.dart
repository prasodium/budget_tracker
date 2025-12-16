import '../database/app_database.dart';
import '../models/transaction_model.dart';

class TransactionRepository {

  // -------- INSERT TRANSACTION --------
  Future<void> insertTransaction(TransactionModel transaction) async {
    final db = await AppDatabase.database;
    await db.insert('transactions', transaction.toMap());
  }

  // -------- GET ALL INCOME --------
  Future<List<TransactionModel>> getAllIncome() async {
    final db = await AppDatabase.database;
    final result = await db.query(
      'transactions',
      where: 'type = ?',
      whereArgs: ['income'],
      orderBy: 'date DESC',
    );

    return result.map((e) => TransactionModel.fromMap(e)).toList();
  }

  // ✅ -------- GET ALL EXPENSE --------
  Future<List<TransactionModel>> getAllExpense() async {
    final db = await AppDatabase.database;
    final result = await db.query(
      'transactions',
      where: 'type = ?',
      whereArgs: ['expense'],
      orderBy: 'date DESC',
    );

    return result.map((e) => TransactionModel.fromMap(e)).toList();
  }
  Future<void> deleteTransaction(int id) async {
    final db = await AppDatabase.database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<List<TransactionModel>> getTransactionsByDateRange(
      DateTime start,
      DateTime end,
      ) async {
    final db = await AppDatabase.database;

    final result = await db.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [
        start.toIso8601String(),
        end.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );

    return result.map((e) => TransactionModel.fromMap(e)).toList();
  }
  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await AppDatabase.database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

}
