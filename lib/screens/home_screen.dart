import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'add_transaction_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String monthLabel(int month) => DateFormat.MMM().format(DateTime(0, month));

  Map<int, double> computeMonthlyTotals(List<QueryDocumentSnapshot> docs, String type) {
    final now = DateTime.now();
    final map = <int, double>{for (var i = 1; i <= 12; i++) i: 0.0};
    for (var d in docs) {
      final data = d.data() as Map<String, dynamic>;
      final ts = data['date'] as Timestamp;
      final dt = ts.toDate();
      if (dt.year != now.year) continue;
      if ((data['type'] ?? '') != type) continue;
      final amt = (data['amount'] as num).toDouble();
      map[dt.month] = map[dt.month]! + amt;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size; // RESPONSIVENESS
    final width = size.width;
    final height = size.height;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final uid = user.uid;

    final cols = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .orderBy('date', descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text('CashWise')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: cols.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;

          double income = 0, expense = 0;
          for (var d in docs) {
            final m = d.data() as Map<String, dynamic>;
            final amt = (m['amount'] as num).toDouble();
            if ((m['type'] ?? '') == 'income') income += amt;
            else expense += amt;
          }

          final incomeMonthly = computeMonthlyTotals(docs, 'income');
          final expenseMonthly = computeMonthlyTotals(docs, 'expense');

          final balance = income - expense;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isSmall = width < 380;   // Small phone detection
              final cardPadding = isSmall ? 10.0 : 16.0;
              final cardRadius = isSmall ? 12.0 : 16.0;
              final iconSize = isSmall ? 20.0 : 26.0;

              return SingleChildScrollView(
                padding: EdgeInsets.all(width * 0.035),
                child: Column(
                  children: [

                    // SUMMARY CARDS
                    Container(
                      padding: EdgeInsets.all(cardPadding),
                      decoration: BoxDecoration(
                        color: Colors.purple,
                        borderRadius: BorderRadius.circular(cardRadius),
                      ),
                      child: Column(
                        children: [
                          summaryCard(
                            title: "Balance",
                            amount: balance,
                            color: Colors.blue,
                            icon: Icons.account_balance_wallet,
                            iconSize: iconSize,
                            isSmall: isSmall,
                          ),

                          SizedBox(height: height * 0.012),

                          Row(
                            children: [
                              Expanded(
                                child: summaryCard(
                                  title: "Income",
                                  amount: income,
                                  color: Colors.green,
                                  icon: Icons.arrow_downward,
                                  iconSize: iconSize,
                                  isSmall: isSmall,
                                ),
                              ),
                              SizedBox(width: width * 0.03),
                              Expanded(
                                child: summaryCard(
                                  title: "Expenses",
                                  amount: expense,
                                  color: Colors.red,
                                  icon: Icons.arrow_upward,
                                  iconSize: iconSize,
                                  isSmall: isSmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: height * 0.02),

                    // CHART
                    SizedBox(
                      height: height * 0.28,
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(width * 0.035),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Monthly (Income vs Expense)"),
                              SizedBox(height: 8),
                              Expanded(
                                child: BarChart(
                                  BarChartData(
                                    alignment: BarChartAlignment.spaceAround,
                                    barTouchData: BarTouchData(enabled: true),
                                    titlesData: FlTitlesData(
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            final idx = value.toInt();
                                            if (idx < 1 || idx > 12) return const SizedBox();
                                            return SideTitleWidget(
                                              axisSide: meta.axisSide,
                                              child: Text(
                                                monthLabel(idx),
                                                style: TextStyle(fontSize: isSmall ? 8 : 10),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: isSmall ? 28 : 40,
                                        ),
                                      ),
                                    ),
                                    gridData: FlGridData(show: true),
                                    borderData: FlBorderData(show: false),
                                    barGroups: List.generate(12, (i) {
                                      final month = i + 1;
                                      final inc = incomeMonthly[month] ?? 0.0;
                                      final exp = expenseMonthly[month] ?? 0.0;
                                      return BarChartGroupData(
                                        x: month,
                                        barRods: [
                                          // INCOME → GREEN
                                          BarChartRodData(
                                            toY: inc,
                                            width: 5,
                                            color: Colors.green,
                                            borderRadius: BorderRadius.circular(4),
                                          ),

                                          // EXPENSE → RED
                                          BarChartRodData(
                                            toY: exp,
                                            width: 5,
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                        ],

                                      );
                                    }),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.02),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Recent Transactions",
                          style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),

                    SizedBox(height: height * 0.01),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: docs.length,
                      itemBuilder: (context, i) {
                        final doc = docs[i];
                        final data = doc.data() as Map<String, dynamic>;
                        final ts = data['date'] as Timestamp;
                        final dt = ts.toDate();
                        final amount = (data['amount'] as num).toDouble();
                        final type = data['type'] as String? ?? 'expense';

                        return Padding(
                          padding: EdgeInsets.only(bottom: height * 0.01),
                          child: Dismissible(
                            key: Key(doc.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                              child: Icon(Icons.delete, color: Colors.white, size: iconSize),
                            ),
                            confirmDismiss: (direction) async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: const Text("Delete"),
                                  content: const Text("Delete this transaction?"),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(c, false),
                                        child: const Text("No")),
                                    TextButton(
                                        onPressed: () => Navigator.pop(c, true),
                                        child: const Text("Yes")),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (_) async {
                              await doc.reference.delete();
                            },
                            child: ListTile(
                              leading: Icon(
                                type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
                                color: type == 'income' ? Colors.green : Colors.red,
                                size: iconSize,
                              ),
                              title: Text(data['description'] ?? "",
                                  style:
                                  TextStyle(fontSize: isSmall ? 13 : 16)),
                              subtitle: Text(DateFormat.yMMMd().format(dt)),
                              trailing: Text(
                                "K${amount.toStringAsFixed(2)}",
                                style: TextStyle(
                                    color: type == 'income'
                                        ? Colors.green
                                        : Colors.red,
                                    fontSize: isSmall ? 13 : 16),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --------------------------
  // RESPONSIVE SUMMARY CARD
  // --------------------------
  Widget summaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
    required double iconSize,
    required bool isSmall,
  }) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 8 : 12),
      decoration: BoxDecoration(
        color: color.withValues(),
        borderRadius: BorderRadius.circular(isSmall ? 12 : 16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 10),

          // FIX: This avoids overflow
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "K${amount.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      )
    );

        }
}
