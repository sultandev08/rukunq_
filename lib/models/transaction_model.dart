enum TransactionType { income, expense }

class CashTransaction {
  final String id;
  final String referenceNumber;
  final DateTime date;
  final String description;
  final TransactionType type;
  final int amount;
  final String monthKey;
  final String monthLabel;
  final String? residentId;
  final String? residentName;
  final String? residentAddress;
  final String paymentMethod;

  const CashTransaction({
    required this.id,
    required this.referenceNumber,
    required this.date,
    required this.description,
    required this.type,
    required this.amount,
    required this.monthKey,
    required this.monthLabel,
    this.residentId,
    this.residentName,
    this.residentAddress,
    this.paymentMethod = 'Tunai',
  });

  bool get isIncome => type == TransactionType.income;
}