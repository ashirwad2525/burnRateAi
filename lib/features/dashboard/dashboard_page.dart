import 'package:flutter/material.dart';
import '../../services/expense_service.dart';
import '../../core/theme/app_colors.dart';
import '../expenses/add_expense_page.dart';
import '../../widgets/spending_chart.dart';
import '../../models/expense_model.dart';
import '../../main.dart';


class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  double availableBalance = 25000;

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  void _showExpenseActions(Expense expense) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(),
              const SizedBox(height: 20),

              _actionTile(
                icon: Icons.edit_outlined,
                title: 'Edit Expense',
                subtitle: 'Modify this entry',
                onTap: () {
                  Navigator.pop(context);
                  _showEditExpenseSheet(expense);
                },
              ),

              const SizedBox(height: 12),

              _actionTile(
                icon: Icons.delete_outline,
                title: 'Delete Expense',
                subtitle: 'Remove this entry',
                onTap: () {
                  ExpenseService.deleteExpense(expense);
                  Navigator.pop(context);
                  setState(() {});
                },
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 64,
            color: Colors.white54,
          ),
          const SizedBox(height: 16),
          const Text(
            'Start tracking your spending',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Small habits today, big savings tomorrow.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddExpensePage(),
                ),
              );
              setState(() {});
            },
            child: const Text('Add your first expense'),
          ),
        ],
      ),
    );
  }

  void _showEditExpenseSheet(Expense expense) {
    final titleController = TextEditingController(text: expense.title);
    final amountController =
    TextEditingController(text: expense.amount.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Expense',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: 'Title',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  hintText: 'Amount',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.all(14),
                  ),
                  onPressed: () {
                    final updated = Expense(
                      id: expense.id,
                      title: titleController.text,
                      amount: double.tryParse(amountController.text) ?? expense.amount,
                      date: expense.date,
                      category: expense.category,
                    );

                    ExpenseService.updateExpense(expense, updated);
                    Navigator.pop(context);
                    setState(() {});
                  },
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Expense> expenses = ExpenseService.getExpenses();

    final double totalSpent =
    expenses.fold(0, (sum, e) => sum + e.amount);

    final double dailyBurnRate = expenses.isEmpty
        ? 0
        : totalSpent /
        (DateTime.now()
            .difference(expenses.first.date)
            .inDays +
            1);

    DateTime? brokeDate;
    if (dailyBurnRate > 0) {
      final daysLeft = (availableBalance / dailyBurnRate).floor();
      brokeDate = DateTime.now().add(Duration(days: daysLeft));
    }

    String riskMessage = '';
    Color riskColor = AppColors.green;

    if (brokeDate != null) {
      final daysLeft = brokeDate.difference(DateTime.now()).inDays;

      if (daysLeft < 15) {
        riskMessage = '🔥 Danger! You may go broke in $daysLeft days';
        riskColor = AppColors.red;
      } else if (daysLeft < 30) {
        riskMessage =
        '⚠️ Warning! Budget carefully ($daysLeft days left)';
        riskColor = Colors.orange;
      } else {
        riskMessage = '😌 Safe zone. You have $daysLeft days';
        riskColor = AppColors.green;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('BurnRate AI'),
        actions: [
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              BurnRateApp.of(context).toggleTheme();
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, size: 28),
        onPressed: () => _showActionSheet(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Column(
                children: [
                  // 🔥 HERO CARD
                  _heroCard(dailyBurnRate),

                  const SizedBox(height: 16),

                  // 🔢 MINI STATS
                  Row(
                    children: [
                    miniStat(
                    'Balance',
                    '₹${availableBalance.toStringAsFixed(0)}',
                    Icons.account_balance_wallet,
                  ),

                      const SizedBox(width: 12),
                      miniStat(
                        'Broke Date',
                        brokeDate == null
                            ? '--'
                            : '${brokeDate.day}-${brokeDate.month}',
                        Icons.warning_amber_rounded,
                      ),
                    ],
                  ),

                  if (riskMessage.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _riskCard(riskMessage, riskColor),
                  ],

                  const SizedBox(height: 24),

                  // 📈 CHART
                  _chartCard(expenses),

                  const SizedBox(height: 24),

                  // 🧾 EXPENSE LIST
                  if (expenses.isEmpty)
                    _emptyState()
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: expenses.length,
                      itemBuilder: (_, index) {
                        return _expenseTile(expenses[index]);
                      },
                    ),


                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= UI COMPONENTS =================

  Widget _heroCard(double burnRate) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7F5AF0), Color(0xFF5A3FE0)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Burn Rate',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            '₹${burnRate.toStringAsFixed(0)} / day',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _riskCard(String message, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        message,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _chartCard(List<Expense> expenses) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spending Trend',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SpendingChart(expenses: expenses),
        ],
      ),
    );
  }

  Widget _expenseTile(Expense e) {
    return Card(
      elevation: 6,
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onLongPress: () => _showExpenseActions(e),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.25),
          child: const Icon(Icons.fastfood, color: Colors.white),
        ),
        title: Text(e.title),
        subtitle: Text(e.category),
        trailing: Text(
          '-₹${e.amount.toStringAsFixed(0)}',
          style: TextStyle(
            color: AppColors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }


  // ================= FAB ACTION SHEET =================

  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(),
              const SizedBox(height: 20),

              _actionTile(
                icon: Icons.add_circle_outline,
                title: 'Add Expense',
                subtitle: 'Log a new spending',
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddExpensePage(),
                    ),
                  );
                  setState(() {});
                },
              ),

              const SizedBox(height: 12),

              _actionTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Set Available Balance',
                subtitle: 'Update your cash balance',
                onTap: () {
                  Navigator.pop(context);
                  _showBalanceSheet();
                },
              ),

              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
  void _showBalanceSheet() {
    final controller =
    TextEditingController(text: availableBalance.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set Available Balance',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  hintText: 'Enter balance',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.all(14),
                  ),
                  onPressed: () {
                    final value = double.tryParse(controller.text);
                    if (value != null && value >= 0) {
                      setState(() {
                        availableBalance = value;
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save Balance'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _sheetHandle() {
    return Container(
      width: 40,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withOpacity(0.2),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }
}

// ================= MINI STAT =================

Widget miniStat(String title, String value, IconData icon) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
