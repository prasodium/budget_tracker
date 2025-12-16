//lib/core/utils/report_exporter.dart

import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../data/models/transaction_model.dart';

class ReportExporter {
  // ---------- EXPORT PDF ----------
  static Future<void> exportPdf({
    required double income,
    required double expense,
    required List<TransactionModel> transactions,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Budget Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),

              pw.Text('Total Income: ₹${income.toStringAsFixed(2)}'),
              pw.Text('Total Expense: ₹${expense.toStringAsFixed(2)}'),
              pw.Text(
                  'Balance: ₹${(income - expense).toStringAsFixed(2)}'),

              pw.SizedBox(height: 20),

              pw.Table.fromTextArray(
                headers: ['Type', 'Amount', 'Category', 'Date'],
                data: transactions.map((t) {
                  return [
                    t.type,
                    '₹${t.amount.toStringAsFixed(2)}',
                    t.category,
                    t.date.toIso8601String().substring(0, 10),
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/budget_report.pdf');
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([XFile(file.path)]);
  }

  // ---------- EXPORT CSV ----------
  static Future<void> exportCsv(
      List<TransactionModel> transactions,
      ) async {
    final rows = [
      ['Type', 'Amount', 'Category', 'Date'],
      ...transactions.map((t) => [
        t.type,
        t.amount,
        t.category,
        t.date.toIso8601String().substring(0, 10),
      ]),
    ];

    final csv = const ListToCsvConverter().convert(rows);

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/budget_report.csv');
    await file.writeAsString(csv);

    await Share.shareXFiles([XFile(file.path)]);
  }
}
