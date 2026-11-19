import 'package:flutter/material.dart';
import 'package:cashwise/services/firestore_service.dart';
import 'package:cashwise/models/transaction_model.dart';
import 'package:cashwise/widgets/stat_card.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: StreamBuilder<List<TransactionModel>>(
        stream: FirestoreService().transactionsStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          final income = data
              .where((t) => t.type == 'income')
              .fold(0.0, (sum, t) => sum + t.amount);

          final expense = data
              .where((t) => t.type == 'expense')
              .fold(0.0, (sum, t) => sum + t.amount);

          final balance = income - expense;

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                StatCard(
                  title: 'Total Income',
                  amount: income,
                  color: Colors.green,
                ),
                const SizedBox(height: 12),
                StatCard(
                  title: 'Total Expense',
                  amount: expense,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                StatCard(
                  title: 'Balance',
                  amount: balance,
                  color: Colors.blue,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
