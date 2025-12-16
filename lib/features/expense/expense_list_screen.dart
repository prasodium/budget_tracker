import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'add_expense_screen.dart';
import 'expense_detail_screen.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final _repo = TransactionRepository();
  late Future<List<TransactionModel>> _expenseFuture;

  @override
  void initState() {
    super.initState();
    _expenseFuture = _repo.getAllExpense();
  }

  void _refresh() {
    setState(() {
      _expenseFuture = _repo.getAllExpense();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<TransactionModel>>(
        future: _expenseFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final expenseList = snapshot.data ?? [];

          if (expenseList.isEmpty) {
            return const Center(child: Text('No expenses recorded'));
          }

          return ListView.builder(
            itemCount: expenseList.length,
            itemBuilder: (context, index) {
              final expense = expenseList[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.arrow_upward,
                    color: Colors.red,
                  ),
                  title: Text(
                    '₹ ${expense.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${expense.category} • ${DateFormat('dd MMM yyyy').format(expense.date)}',
                  ),
                  onTap: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ExpenseDetailScreen(transaction: expense),
                      ),
                    );

                    if (updated == true) {
                      _refresh();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
