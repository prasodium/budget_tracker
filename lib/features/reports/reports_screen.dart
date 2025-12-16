import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/utils/report_exporter.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _repo = TransactionRepository();

  DateTime _startDate =
  DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime.now();

  double totalIncome = 0;
  double totalExpense = 0;

  List<TransactionModel> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    final data =
    await _repo.getTransactionsByDateRange(_startDate, _endDate);

    double income = 0;
    double expense = 0;

    for (final t in data) {
      if (t.type == 'income') {
        income += t.amount;
      } else if (t.type == 'expense') {
        expense += t.amount;
      }
    }

    if (!mounted) return;

    setState(() {
      _transactions = data;
      totalIncome = income;
      totalExpense = expense;
    });
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: _startDate,
        end: _endDate,
      ),
    );

    if (range != null) {
      _startDate = range.start;
      _endDate = range.end;
      await _loadReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export PDF',
            onPressed: () {
              ReportExporter.exportPdf(
                income: totalIncome,
                expense: totalExpense,
                transactions: _transactions,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.table_chart),
            tooltip: 'Export CSV',
            onPressed: () {
              ReportExporter.exportCsv(_transactions);
            },
          ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _pickDateRange,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- SUMMARY ----------
            Row(
              children: [
                Expanded(
                  child:
                  _summaryCard('Income', totalIncome, Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child:
                  _summaryCard('Expense', totalExpense, Colors.red),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    'Balance',
                    balance,
                    balance >= 0 ? Colors.blue : Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ---------- PIE CHART ----------
            Text(
              'Income vs Expense',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _pieChart(),

            const SizedBox(height: 24),

            // ---------- BAR CHART ----------
            Text(
              'Monthly Expense Trend',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _barChart(),

            const SizedBox(height: 24),

            // ---------- TRANSACTIONS ----------
            Text(
              'Transactions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),

            _transactions.isEmpty
                ? const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No data for selected range'),
              ),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _transactions.length,
              itemBuilder: (context, index) {
                final t = _transactions[index];
                return ListTile(
                  leading: Icon(
                    t.type == 'income'
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: t.type == 'income'
                        ? Colors.green
                        : Colors.red,
                  ),
                  title: Text(
                    '₹ ${t.amount.toStringAsFixed(2)}',
                  ),
                  subtitle: Text(
                    '${t.category} • ${DateFormat('dd MMM yyyy').format(t.date)}',
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------- PIE CHART ----------
  Widget _pieChart() {
    if (totalIncome == 0 && totalExpense == 0) {
      return const Center(child: Text('No data to show chart'));
    }

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 40,
          sections: [
            PieChartSectionData(
              value: totalIncome,
              color: Colors.green,
              title: 'Income\n₹${totalIncome.toStringAsFixed(0)}',
              radius: 70,
              titleStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            PieChartSectionData(
              value: totalExpense,
              color: Colors.red,
              title: 'Expense\n₹${totalExpense.toStringAsFixed(0)}',
              radius: 70,
              titleStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- BAR CHART ----------
  Widget _barChart() {
    final Map<int, double> monthlyExpense = {};

    for (var t in _transactions) {
      if (t.type == 'expense') {
        monthlyExpense[t.date.month] =
            (monthlyExpense[t.date.month] ?? 0) + t.amount;
      }
    }

    if (monthlyExpense.isEmpty) {
      return const Center(child: Text('No expense data'));
    }

    final bars = monthlyExpense.entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value,
            color: Colors.red,
            width: 14,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();

    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          barGroups: bars,
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  return Text(
                    DateFormat('MMM')
                        .format(DateTime(0, value.toInt())),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  // ---------- SUMMARY CARD ----------
  Widget _summaryCard(
      String title,
      double value,
      Color color,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 8),
            Text(
              '₹ ${value.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
