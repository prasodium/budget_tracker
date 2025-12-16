import 'package:flutter/material.dart';

import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _repo = TransactionRepository();

  double totalIncome = 0;
  double totalExpense = 0;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final incomeList = await _repo.getAllIncome();
    final expenseList = await _repo.getAllExpense();

    double incomeSum = 0;
    double expenseSum = 0;

    for (TransactionModel t in incomeList) {
      incomeSum += t.amount;
    }

    for (TransactionModel t in expenseList) {
      expenseSum += t.amount;
    }

    if (!mounted) return;

    setState(() {
      totalIncome = incomeSum;
      totalExpense = expenseSum;
    });
  }

  @override
  Widget build(BuildContext context) {
    final balance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadSummary,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // -------- SUMMARY CARDS --------
            Row(
              children: [
                _summaryCard(
                  title: 'Income',
                  amount: totalIncome,
                  color: Colors.green,
                  icon: Icons.arrow_downward,
                ),
                const SizedBox(width: 12),
                _summaryCard(
                  title: 'Expense',
                  amount: totalExpense,
                  color: Colors.red,
                  icon: Icons.arrow_upward,
                ),
              ],
            ),
            const SizedBox(height: 12),

            _summaryCard(
              title: 'Balance',
              amount: balance,
              color: balance >= 0 ? Colors.blue : Colors.red,
              icon: Icons.account_balance_wallet,
              fullWidth: true,
            ),

            const SizedBox(height: 24),

            // -------- INFO CARD --------
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.insights, size: 32),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pull down to refresh dashboard data',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------- SUMMARY CARD --------
  Widget _summaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
    bool fullWidth = false,
  }) {
    return Expanded(
      flex: fullWidth ? 2 : 1,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₹ ${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
