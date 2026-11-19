import 'package:flutter/material.dart';


class StatCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;


  const StatCard({super.key, required this.title, required this.amount, required this.color});


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        Text('K${amount.toStringAsFixed(2)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      ]),
    );
  }
}