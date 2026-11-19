import 'package:flutter/material.dart';


class BalanceCard extends StatelessWidget {
  final double income;
  final double expense;


  const BalanceCard({super.key, required this.income, required this.expense});


  @override
  Widget build(BuildContext context) {
    final balance = income - expense;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Total Balance', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Text('K${balance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text('Income: K${income.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white))),
          Expanded(child: Text('Expense: K${expense.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white))),
        ])
      ]),
    );
  }
}