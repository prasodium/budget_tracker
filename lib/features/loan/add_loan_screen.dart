import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/loan_model.dart';
import '../../data/repositories/loan_repository.dart';

class AddLoanScreen extends StatefulWidget {
  const AddLoanScreen({super.key});

  @override
  State<AddLoanScreen> createState() => _AddLoanScreenState();
}

class _AddLoanScreenState extends State<AddLoanScreen> {
  final _personController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final _repo = LoanRepository();

  String _type = 'lent';
  DateTime _date = DateTime.now();

  Future<void> _saveLoan() async {
    if (_personController.text.isEmpty ||
        _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Person & amount required')),
      );
      return;
    }

    final amount = double.parse(_amountController.text);

    final loan = LoanModel(
      personName: _personController.text,
      type: _type,
      amount: amount,
      remainingAmount: amount,
      date: _date,
      note: _noteController.text,
    );

    await _repo.insertLoan(loan);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Loan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _personController,
              decoration: const InputDecoration(
                labelText: 'Person Name',
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField(
              value: _type,
              items: const [
                DropdownMenuItem(
                  value: 'lent',
                  child: Text('Money Lent'),
                ),
                DropdownMenuItem(
                  value: 'borrowed',
                  child: Text('Money Borrowed'),
                ),
              ],
              onChanged: (v) => setState(() => _type = v!),
              decoration: const InputDecoration(
                labelText: 'Type',
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveLoan,
                child: const Text('SAVE LOAN'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
