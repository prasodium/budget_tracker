import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'add_income_screen.dart';
import 'income_detail_screen.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class IncomeListScreen extends StatefulWidget {
  const IncomeListScreen({super.key});

  @override
  State<IncomeListScreen> createState() => _IncomeListScreenState();
}

class _IncomeListScreenState extends State<IncomeListScreen> {
  final _repo = TransactionRepository();
  late Future<List<TransactionModel>> _incomeFuture;

  @override
  void initState() {
    super.initState();
    _incomeFuture = _repo.getAllIncome();
  }

  void _refresh() {
    setState(() {
      _incomeFuture = _repo.getAllIncome();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Income')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
          );
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<TransactionModel>>(
        future: _incomeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final incomeList = snapshot.data ?? [];

          if (incomeList.isEmpty) {
            return const Center(child: Text('No income recorded'));
          }

          return ListView.builder(
            itemCount: incomeList.length,
            itemBuilder: (context, index) {
              final income = incomeList[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.arrow_downward,
                    color: Colors.green,
                  ),
                  title: Text(
                    '₹ ${income.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${income.category} • ${DateFormat('dd MMM yyyy').format(income.date)}',
                  ),
                  onTap: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            IncomeDetailScreen(transaction: income),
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
