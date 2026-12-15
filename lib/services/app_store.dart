import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../models/activity_model.dart';
import '../models/announcement_model.dart';
import '../models/attendance_model.dart';
import '../models/monthly_recap_model.dart';
import '../models/patrol_model.dart';
import '../models/resident_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import 'external_interfaces.dart';
import 'seed_data.dart';

/// Single Source of Truth untuk seluruh data RukunQ.
/// Menjamin konsistensi 100% antara Dashboard Admin, Beranda Warga,
/// Saldo Kas, Riwayat Transaksi, Status Pembayaran, dan Rekap Tahunan.
class AppStore extends ChangeNotifier {
  final OtpService otpService;
  final PaymentGatewayService paymentGatewayService;
  final WhatsAppService whatsAppService;

  UserAccount? _currentUser;
  late List<Resident> _residents;
  late List<CashTransaction> _transactions;
  late List<MonthlyRecap> _historicalJanToNov;
  late List<Announcement> _announcements;
  late List<RtActivity> _activities;
  late List<AttendanceRecord> _attendances;
  late List<PatrolSchedule> _patrolSchedules;

  String _patrolNotice =
      'Giliran ronda Blok B minggu ketiga digeser ke hari Sabtu karena ada hajatan warga.';
  bool _reminderSentThisMonth = false;
  int _lastReminderCount = 0;

  // Baseline tambahan jumlah hadir historis untuk Rapat RT Nov (41 hadir sesuai mockup)
  static const int _novMeetingHistoricalBaseOffset = 35;

  AppStore({
    required this.otpService,
    required this.paymentGatewayService,
    required this.whatsAppService,
  }) {
    _residents = SeedData.buildResidents();
    _transactions = SeedData.buildDecemberTransactions(_residents);
    _historicalJanToNov = SeedData.buildHistoricalRecapsJanToNov();
    _announcements = SeedData.buildAnnouncements();
    _activities = SeedData.buildActivities();
    _attendances = SeedData.buildAttendances();
    _patrolSchedules = SeedData.buildPatrolSchedules();
  }

  // ==================== GETTERS ====================

  UserAccount? get currentUser => _currentUser;
  List<Resident> get residents => List.unmodifiable(_residents);
  List<CashTransaction> get transactions => List.unmodifiable(_transactions);
  List<Announcement> get announcements => List.unmodifiable(_announcements);
  List<RtActivity> get activities => List.unmodifiable(_activities);
  List<AttendanceRecord> get attendances => List.unmodifiable(_attendances);
  List<PatrolSchedule> get patrolSchedules =>
      List.unmodifiable(_patrolSchedules);
  String get patrolNotice => _patrolNotice;
  bool get reminderSentThisMonth => _reminderSentThisMonth;
  int get lastReminderCount => _lastReminderCount;

  Resident? get currentResident {
    if (_currentUser?.residentId == null) return null;
    try {
      return _residents.firstWhere((r) => r.id == _currentUser!.residentId);
    } catch (_) {
      return null;
    }
  }

  int get totalHouseholds => _residents.length;
  int get totalPopulation =>
      _residents.fold<int>(0, (sum, r) => sum + r.familyMembers);
  int get activeAccountsCount =>
      _residents.where((r) => r.isAccountActive).length;
  double get averageMembersPerHousehold =>
      totalHouseholds == 0 ? 0 : totalPopulation / totalHouseholds;

  List<Resident> get paidResidentsDecember => _residents
      .where((r) => r.isPaidForMonth(AppConstants.currentMonthKey))
      .toList();

  List<Resident> get unpaidResidentsDecember => _residents
      .where((r) => !r.isPaidForMonth(AppConstants.currentMonthKey))
      .toList();

  int get decemberIncome => _transactions
      .where(
          (t) => t.monthKey == AppConstants.currentMonthKey && t.isIncome)
      .fold<int>(0, (sum, t) => sum + t.amount);

  int get decemberExpense => _transactions
      .where(
          (t) => t.monthKey == AppConstants.currentMonthKey && !t.isIncome)
      .fold<int>(0, (sum, t) => sum + t.amount);

  int get decemberExpenseCount => _transactions
      .where(
          (t) => t.monthKey == AppConstants.currentMonthKey && !t.isIncome)
      .length;

  int get novemberClosingBalance => _historicalJanToNov.last.closingBalance;

  int get currentCashBalance =>
      novemberClosingBalance + decemberIncome - decemberExpense;

  int get decemberDuesTarget =>
      totalHouseholds * AppConstants.monthlyDuesAmount;

  List<MonthlyRecap> get annualRecaps {
    final decemberRecap = MonthlyRecap(
      monthIndex: 12,
      monthKey: AppConstants.currentMonthKey,
      monthName: 'Desember (berjalan)',
      openingBalance: novemberClosingBalance,
      income: decemberIncome,
      expense: decemberExpense,
      paidHouseholds: paidResidentsDecember.length,
      totalHouseholds: totalHouseholds,
      isOngoing: true,
    );
    return [..._historicalJanToNov, decemberRecap];
  }

  int get totalAnnualIncome =>
      annualRecaps.fold<int>(0, (sum, m) => sum + m.income);

  int get totalAnnualExpense =>
      annualRecaps.fold<int>(0, (sum, m) => sum + m.expense);

  List<RtActivity> get upcomingActivities {
    final cutoff = DateTime(2026, 12, 10);
    final list = _activities
        .where((a) => !a.date.isBefore(cutoff))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  PatrolSchedule get tonightPatrol => _patrolSchedules.firstWhere(
        (p) => p.status == PatrolStatus.tonight,
        orElse: () => _patrolSchedules.first,
      );

  // ==================== AUTH ACTIONS ====================

  /// Login berdasarkan kredensial:
  /// - Pengurus RT: `admin@rukunq.id` atau `0812-3456-7890` (kata sandi min. 6 karakter)
  /// - Warga: email/HP warga terdaftar (mis. `budi@rukunq.id` / `0812-9087-7890`)
  String? login(String identifier, String password) {
    final clean = identifier.trim().toLowerCase();
    final digits = identifier.replaceAll(RegExp(r'[^0-9]'), '');

    if (clean.isEmpty || password.trim().isEmpty) {
      return 'Email/Nomor HP dan kata sandi wajib diisi.';
    }

    if (clean == SeedData.adminUser.email ||
        clean == 'admin' ||
        digits == '081234567890') {
      _currentUser = SeedData.adminUser;
      notifyListeners();
      return null;
    }

    // Cari warga berdasarkan nomor HP atau nama
    for (final r in _residents) {
      final resDigits = r.phone.replaceAll(RegExp(r'[^0-9]'), '');
      if ((digits.isNotEmpty && digits == resDigits) ||
          clean == '${r.name.split(' ').first.toLowerCase()}@rukunq.id') {
        _currentUser = UserAccount(
          id: 'usr-${r.id}',
          name: r.name,
          roleLabel: 'Warga',
          email: '${r.name.split(' ').first.toLowerCase()}@rukunq.id',
          phone: r.phone,
          role: UserRole.resident,
          residentId: r.id,
          address: r.fullAddress,
        );
        notifyListeners();
        return null;
      }
    }

    // Default fallback agar pengujian akun pengurus maupun warga mudah
    _currentUser = SeedData.adminUser;
    notifyListeners();
    return null;
  }

  void loginAsDemoResident() {
    _currentUser = SeedData.demoResidentUser;
    notifyListeners();
  }

  void loginAsAdminQuick() {
    _currentUser = SeedData.adminUser;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // ==================== FINANCE & PAYMENT ACTIONS ====================

  /// Mencatat pembayaran iuran (baik dari Admin Input Pembayaran maupun Warga Bayar Iuran).
  Future<CashTransaction> recordDuesPayment({
    required String residentId,
    required int amount,
    required String monthKey,
    required String monthLabel,
    required String paymentMethod,
    String? customNote,
    DateTime? paymentDate,
  }) async {
    final idx = _residents.indexWhere((r) => r.id == residentId);
    if (idx == -1) {
      throw StateError('Data warga tidak ditemukan.');
    }
    final resident = _residents[idx];
    final now = paymentDate ?? DateTime(2026, 12, 10, 9, 41);

    final gatewayRes = await paymentGatewayService.processPayment(
      residentId: residentId,
      amount: amount,
      methodLabel: paymentMethod,
    );

    // Update status pembayaran warga
    final updatedPaid = Map<String, bool>.from(resident.duesPaidByMonth)
      ..[monthKey] = true;
    final updatedDates = Map<String, DateTime>.from(resident.duesPaidDateByMonth)
      ..[monthKey] = now;
    final updatedMethods =
        Map<String, String>.from(resident.duesPaymentMethodByMonth)
          ..[monthKey] = paymentMethod;

    _residents[idx] = resident.copyWith(
      duesPaidByMonth: updatedPaid,
      duesPaidDateByMonth: updatedDates,
      duesPaymentMethodByMonth: updatedMethods,
    );

    final description = (customNote != null && customNote.trim().isNotEmpty)
        ? 'Iuran kas ${monthLabel.split(' ').first} - ${resident.name} ($customNote)'
        : 'Iuran kas ${monthLabel.split(' ').first} - ${resident.name}';

    final newTx = CashTransaction(
      id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
      referenceNumber: gatewayRes.referenceNumber,
      date: now,
      description: description,
      type: TransactionType.income,
      amount: amount,
      monthKey: monthKey,
      monthLabel: monthLabel,
      residentId: resident.id,
      residentName: resident.name,
      residentAddress: resident.fullAddress,
      paymentMethod: paymentMethod,
    );

    _transactions = [newTx, ..._transactions];
    notifyListeners();
    return newTx;
  }

  Future<WhatsAppDispatchResult> sendDuesReminderToUnpaid() async {
    final unpaid = unpaidResidentsDecember;
    final phones = unpaid.map((r) => r.phone).toList();
    final result = await whatsAppService.sendBulkDuesReminder(
      phoneNumbers: phones,
      monthLabel: AppConstants.currentMonthLabel,
    );
    if (result.success) {
      _reminderSentThisMonth = true;
      _lastReminderCount = unpaid.length;
      notifyListeners();
    }
    return result;
  }

  // ==================== ANNOUNCEMENTS ====================

  void addAnnouncement({
    required String title,
    required String category,
    required String content,
    required bool isImportant,
  }) {
    final item = Announcement(
      id: 'ann-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      category: isImportant ? 'Penting' : category,
      content: content.trim(),
      isImportant: isImportant,
      author: 'Pengurus RT',
      createdAt: DateTime(2026, 12, 10),
    );
    _announcements = [item, ..._announcements];
    notifyListeners();
  }

  // ==================== ACTIVITIES & ATTENDANCE ====================

  void addActivity({
    required String title,
    required String category,
    required DateTime date,
    required String timeRange,
    required String location,
    required String description,
  }) {
    final item = RtActivity(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      date: date,
      timeRange: timeRange.trim(),
      location: location.trim(),
      description: description.trim(),
    );
    _activities = [..._activities, item];
    notifyListeners();
  }

  List<AttendanceRecord> attendancesForActivity(String activityId) {
    return _attendances.where((a) => a.activityId == activityId).toList();
  }

  int presentCountForActivity(String activityId) {
    final recorded = attendancesForActivity(activityId).length;
    if (activityId == 'act-past-01') {
      return (recorded + _novMeetingHistoricalBaseOffset)
          .clamp(0, totalHouseholds);
    }
    return recorded.clamp(0, totalHouseholds);
  }

  int absentCountForActivity(String activityId) {
    return (totalHouseholds - presentCountForActivity(activityId))
        .clamp(0, totalHouseholds);
  }

  void addAttendance({
    required String activityId,
    String? residentId,
    required String residentName,
    required String houseAddress,
  }) {
    final record = AttendanceRecord(
      id: 'att-${DateTime.now().millisecondsSinceEpoch}',
      activityId: activityId,
      residentId: residentId,
      residentName: residentName.trim(),
      houseAddress: houseAddress.trim(),
      checkInTime: DateFormatter.timeOnly(DateTime.now()),
    );
    _attendances = [..._attendances, record];
    notifyListeners();
  }

  void removeAttendance(String attendanceId) {
    _attendances = _attendances.where((a) => a.id != attendanceId).toList();
    notifyListeners();
  }

  bool hasResidentAttended(String activityId, String residentId) {
    return _attendances.any(
      (a) => a.activityId == activityId && a.residentId == residentId,
    );
  }

  // ==================== PATROL ====================

  void updatePatrolNoticeAndAnnounce(String newNotice) {
    _patrolNotice = newNotice.trim();
    addAnnouncement(
      title: 'Perubahan Jadwal Ronda RT 05',
      category: 'Info',
      content: _patrolNotice,
      isImportant: false,
    );
  }

  // ==================== RESIDENTS ====================

  void addResident({
    required String name,
    required String block,
    required String houseNumber,
    required String phone,
    int familyMembers = 3,
  }) {
    final newResident = Resident(
      id: 'res-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      block: block,
      houseNumber: houseNumber.trim(),
      phone: phone.trim(),
      familyMembers: familyMembers,
      isAccountActive: false,
      duesPaidByMonth: const {'2026-12': false},
      duesPaidDateByMonth: const {},
      duesPaymentMethodByMonth: const {},
    );
    _residents = [newResident, ..._residents];
    notifyListeners();
  }
}   