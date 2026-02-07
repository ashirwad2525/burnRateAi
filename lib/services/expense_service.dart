import '../models/expense_model.dart';

class ExpenseService {
  static final List<Expense> _expenses = [];

  static List<Expense> getExpenses() {
    return _expenses;
  }

  static void addExpense(Expense expense) {
    _expenses.add(expense);
  }

  static void deleteExpense(Expense expense) {
    _expenses.remove(expense);
  }

  static void updateExpense(Expense oldExpense, Expense newExpense) {
    final index = _expenses.indexOf(oldExpense);
    if (index != -1) {
      _expenses[index] = newExpense;
    }
  }
}
