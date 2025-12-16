import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionModel transaction;

  const EditTransactionScreen({super.key, required this.transaction});

  @override
  State<EditTransactionScreen> createState() =>
      _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();

  late DateTime _date;
  final _repo = TransactionRepository();

  @override
  void initState() {
    super.initState();
    _amountController.text =
        widget.transaction.amount.toString();
    _categoryController.text = widget.transaction.category;
    _noteController.text = widget.transaction.note ?? '';
    _date = widget.transaction.date;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    final updated = TransactionModel(
      id: widget.transaction.id,
      type: widget.transaction.type,
      amount: double.parse(_amountController.text),
      category: _categoryController.text,
      date: _date,
      note: _noteController.text,
    );

    await _repo.updateTransaction(updated);

    if (!mounted) return;
    Navigator.pop(context, true); // ✅ return success
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration:
              const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _categoryController,
              decoration:
              const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 12),

            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration:
                const InputDecoration(labelText: 'Date'),
                child:
                Text(DateFormat('dd MMM yyyy').format(_date)),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _noteController,
              decoration:
              const InputDecoration(labelText: 'Note'),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('SAVE CHANGES'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
