class Resident {
  final String id;
  final String name;
  final String block;
  final String houseNumber;
  final String phone;
  final int familyMembers;
  final bool isAccountActive;
  final Map<String, bool> duesPaidByMonth;
  final Map<String, DateTime> duesPaidDateByMonth;
  final Map<String, String> duesPaymentMethodByMonth;

  const Resident({
    required this.id,
    required this.name,
    required this.block,
    required this.houseNumber,
    required this.phone,
    required this.familyMembers,
    required this.isAccountActive,
    required this.duesPaidByMonth,
    required this.duesPaidDateByMonth,
    required this.duesPaymentMethodByMonth,
  });

  String get fullAddress => '$block No. $houseNumber';

  String get displayLabel => '$name - $fullAddress';

  bool isPaidForMonth(String monthKey) => duesPaidByMonth[monthKey] ?? false;

  DateTime? paidDateForMonth(String monthKey) => duesPaidDateByMonth[monthKey];

  String? paymentMethodForMonth(String monthKey) =>
      duesPaymentMethodByMonth[monthKey];

  Resident copyWith({
    String? name,
    String? block,
    String? houseNumber,
    String? phone,
    int? familyMembers,
    bool? isAccountActive,
    Map<String, bool>? duesPaidByMonth,
    Map<String, DateTime>? duesPaidDateByMonth,
    Map<String, String>? duesPaymentMethodByMonth,
  }) {
    return Resident(
      id: id,
      name: name ?? this.name,
      block: block ?? this.block,
      houseNumber: houseNumber ?? this.houseNumber,
      phone: phone ?? this.phone,
      familyMembers: familyMembers ?? this.familyMembers,
      isAccountActive: isAccountActive ?? this.isAccountActive,
      duesPaidByMonth: duesPaidByMonth ?? this.duesPaidByMonth,
      duesPaidDateByMonth: duesPaidDateByMonth ?? this.duesPaidDateByMonth,
      duesPaymentMethodByMonth:
          duesPaymentMethodByMonth ?? this.duesPaymentMethodByMonth,
    );
  }
}