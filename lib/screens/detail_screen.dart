import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../database/db_helper.dart';
import '../utils/currency_format.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  final TransactionModel transaction;

  const DetailScreen({super.key, required this.transaction});

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Data"),
        content: const Text("Yakin ingin menghapus transaksi ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DbHelper().deleteTransaction(transaction.id!);
              if (context.mounted) {
                Navigator.pop(ctx); // Tutup dialog
                Navigator.pop(context); // Kembali ke list
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Transaksi"), backgroundColor: Colors.teal),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Keterangan:", style: TextStyle(color: Colors.grey)),
            Text(transaction.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text("Nominal:", style: TextStyle(color: Colors.grey)),
            Text(
              CurrencyFormat.convertToIdr(transaction.amount, 0),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: transaction.type == 'income' ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            const Text("Tanggal:", style: TextStyle(color: Colors.grey)),
            Text(transaction.date, style: const TextStyle(fontSize: 16)),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FormScreen(transaction: transaction),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete, color: Colors.white),
                    label: const Text("Hapus", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}