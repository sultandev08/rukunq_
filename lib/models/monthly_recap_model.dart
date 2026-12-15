class MonthlyRecap {
  final int monthIndex; // 1..12
  final String monthKey; // '2026-01'..'2026-12'
  final String monthName;
  final int openingBalance;
  final int income;
  final int expense;
  final int paidHouseholds;
  final int totalHouseholds;
  final bool isOngoing;

  const MonthlyRecap({
    required this.monthIndex,
    required this.monthKey,
    required this.monthName,
    required this.openingBalance,
    required this.income,
    required this.expense,
    required this.paidHouseholds,
    required this.totalHouseholds,
    this.isOngoing = false,
  });

  int get closingBalance => openingBalance + income - expense;
}