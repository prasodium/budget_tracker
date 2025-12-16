import 'package:flutter/material.dart';

import 'add_loan_screen.dart';
import '../../data/models/loan_model.dart';
import '../../data/repositories/loan_repository.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class LoanListScreen extends StatefulWidget {
  const LoanListScreen({super.key});

  @override
  State<LoanListScreen> createState() => _LoanListScreenState();
}

class _LoanListScreenState extends State<LoanListScreen> {
  final _loanRepo = LoanRepository();
  final _transactionRepo = TransactionRepository();

  late Future<List<LoanModel>> _loanFuture;

  @override
  void initState() {
    super.initState();
    _loanFuture = _loanRepo.getAllLoans();
  }

  // ✅ MARK LOAN AS PAID
  Future<void> _markLoanAsPaid(LoanModel loan) async {
    // 1️⃣ Update loan remaining amount to 0
    await _loanRepo.updateRemainingAmount(loan.id!, 0);

    // 2️⃣ If money was LENT → add as INCOME
    if (loan.type == 'lent') {
      await _transactionRepo.insertTransaction(
        TransactionModel(
          type: 'income',
          amount: loan.remainingAmount,
          category: 'Loan Return (${loan.personName})',
          date: DateTime.now(),
          note: 'Loan repaid',
        ),
      );
    }

    // 3️⃣ Refresh UI
    setState(() {
      _loanFuture = _loanRepo.getAllLoans();
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Loan marked as paid')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loans')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddLoanScreen()),
          );
          setState(() {
            _loanFuture = _loanRepo.getAllLoans();
          });
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<LoanModel>>(
        future: _loanFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No loans recorded'));
          }

          final loans = snapshot.data!;

          return ListView.builder(
            itemCount: loans.length,
            itemBuilder: (context, index) {
              final loan = loans[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: ListTile(
                  leading: Icon(
                    loan.type == 'lent'
                        ? Icons.arrow_outward
                        : Icons.arrow_downward,
                    color: loan.type == 'lent'
                        ? Colors.green
                        : Colors.red,
                  ),
                  title: Text(
                    loan.personName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Remaining: ₹${loan.remainingAmount.toStringAsFixed(2)}',
                  ),
                  trailing: loan.remainingAmount == 0
                      ? const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  )
                      : loan.type == 'lent'
                      ? TextButton(
                    onPressed: () =>
                        _markLoanAsPaid(loan),
                    child: const Text('Mark Paid'),
                  )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
