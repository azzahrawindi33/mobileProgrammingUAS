import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';

class FormScreen extends StatefulWidget {
  final TransactionModel?
  transaction; // Jika null = Mode Tambah, Jika ada = Mode Edit

  const FormScreen({super.key, this.transaction});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _type = 'expense';
  final _dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Cek apakah mode Edit
    if (widget.transaction != null) {
      _titleController.text = widget.transaction!.title;
      _amountController.text = widget.transaction!.amount.toString();
      _type = widget.transaction!.type;
      _dateController.text = widget.transaction!.date;
    }
  }

  void _saveData() async {
    if (_formKey.currentState!.validate()) {
      final newTransaction = TransactionModel(
        id: widget.transaction?.id,
        title: _titleController.text,
        amount: int.parse(_amountController.text),
        type: _type,
        date: _dateController.text,
      );

      if (widget.transaction == null) {
        await DbHelper().insertTransaction(newTransaction);
      } else {
        await DbHelper().updateTransaction(newTransaction);
      }

      if (mounted) Navigator.pop(context); // Kembali ke layar sebelumnya
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? "Tambah Data" : "Edit Data"),
        backgroundColor: Colors.teal,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Keterangan"),
              validator: (val) => val!.isEmpty ? "Harus diisi" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Nominal"),
              validator: (val) => val!.isEmpty ? "Harus diisi" : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField(
              initialValue: _type,
              items: const [
                DropdownMenuItem(value: 'income', child: Text("Pemasukan")),
                DropdownMenuItem(value: 'expense', child: Text("Pengeluaran")),
              ],
              onChanged: (val) => setState(() => _type = val.toString()),
              decoration: const InputDecoration(labelText: "Tipe"),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Tanggal",
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  _dateController.text = DateFormat(
                    'yyyy-MM-dd',
                  ).format(picked);
                }
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.all(15),
              ),
              onPressed: _saveData,
              child: Text(
                widget.transaction == null ? "SIMPAN" : "UPDATE",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
