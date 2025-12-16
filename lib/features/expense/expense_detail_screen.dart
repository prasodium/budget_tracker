import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/transaction_model.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final TransactionModel transaction;

  const ExpenseDetailScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('Amount', '₹ ${transaction.amount.toStringAsFixed(2)}'),
            _row('Category', transaction.category),
            _row('Date',
                DateFormat('dd MMM yyyy').format(transaction.date)),
            if (transaction.note != null && transaction.note!.isNotEmpty)
              _row('Note', transaction.note!),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text('$title: ',
              style:
              const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
