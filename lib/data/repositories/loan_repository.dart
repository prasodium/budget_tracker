import '../database/app_database.dart';
import '../models/loan_model.dart';

class LoanRepository {
  Future<void> insertLoan(LoanModel loan) async {
    final db = await AppDatabase.database;
    await db.insert('loans', loan.toMap());
  }

  Future<List<LoanModel>> getAllLoans() async {
    final db = await AppDatabase.database;
    final result = await db.query(
      'loans',
      orderBy: 'date DESC',
    );

    return result.map((e) => LoanModel.fromMap(e)).toList();
  }

  Future<void> updateRemainingAmount(int id, double remaining) async {
    final db = await AppDatabase.database;
    await db.update(
      'loans',
      {'remaining_amount': remaining},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
