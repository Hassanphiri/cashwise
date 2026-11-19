import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart'; // ⬅ ADD THIS AT THE TOP

class AddTransactionScreen extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? initialData;

  const AddTransactionScreen({super.key, this.docId, this.initialData});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();
  String type = "income";
  DateTime date = DateTime.now();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      final d = widget.initialData!;
      amountController.text = (d['amount'] ?? '').toString();
      descriptionController.text = (d['description'] ?? '').toString();
      type = d['type'] ?? 'income';
      final ts = d['date'];
      if (ts is Timestamp) date = ts.toDate();
    }
  }

  Future<void> saveTransaction() async {
    final text = amountController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Amount is required")),
      );
      return;
    }

    final amount = double.tryParse(text);

    // 🔒 SAFETY CHECK (CRITICAL)
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Amount must be greater than zero")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => loading = true);

    final uid = user.uid;
    final collection = FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("transactions");

    final payload = {
      "type": type,
      "amount": amount, // ✅ SAFE AMOUNT ONLY
      "description": descriptionController.text,
      "date": Timestamp.fromDate(date),
    };

    try {
      if (widget.docId != null) {
        await collection.doc(widget.docId!).update(payload);
      } else {
        await collection.add(payload);
      }

      if (context.mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }


  Future<void> pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => date = d);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.docId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Edit Transaction" : "Add Transaction")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField(
              value: type,
              items: const [
                DropdownMenuItem(value: "income", child: Text("Income")),
                DropdownMenuItem(value: "expense", child: Text("Expense")),
              ],
              onChanged: (v) => setState(() => type = v!),
              decoration: const InputDecoration(labelText: "Type"),
            ),
            TextFormField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                labelText: "Amount",
                prefixText: "K ",
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Amount is required";
                }

                final amount = double.tryParse(value);
                if (amount == null) {
                  return "Enter a valid number";
                }

                if (amount <= 0) {
                  return "Amount must be greater than zero";
                }

                return null;
              },
            ),


            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text("Date: ${date.toLocal().toString().split(' ').first}"),
                const SizedBox(width: 12),
                TextButton(onPressed: pickDate, child: const Text("Change")),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : saveTransaction,
              child: loading ? const CircularProgressIndicator() : Text(isEditing ? "Save" : "Add"),
            ),
          ],
        ),
      ),
    );
  }
}
