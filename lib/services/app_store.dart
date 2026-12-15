import 'package:flutter/foundation.dart';
import '../models/attendance_model.dart';
import '../core/constants/app_constants.dart';
import '../models/activity_model.dart';
import '../models/announcement_model.dart';
import '../models/monthly_recap_model.dart';
import '../models/patrol_model.dart';
import '../models/resident_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'external_interfaces.dart';

class AppStore extends ChangeNotifier {
  final ApiService apiService;
  final OtpService otpService;
  final PaymentGatewayService paymentGatewayService;
  final WhatsAppService whatsAppService;

  UserAccount? _currentUser;
  List<Resident> _residents = [];
  List<CashTransaction> _transactions = [];
  List<MonthlyRecap> _historicalRecaps = [];
  List<Announcement> _announcements = [];
  List<RtActivity> _activities = [];
  List<AttendanceRecord> _attendances = [];
  final Map<String, int> _activityBaseOffsets = {};
  List<PatrolSchedule> _patrolSchedules = [];
  String _patrolNotice = '';

  bool _isSyncing = false;
  bool _reminderSentThisMonth = false;
  int _lastReminderCount = 0;

  AppStore({
    required this.apiService,
    required this.otpService,
    required this.paymentGatewayService,
    required this.whatsAppService,
  });

  // Getters State Utama
  bool get isSyncing => _isSyncing;
  UserAccount? get currentUser => _currentUser;
  List<Resident> get residents => List.unmodifiable(_residents);
  List<CashTransaction> get transactions => List.unmodifiable(_transactions);
  List<Announcement> get announcements => List.unmodifiable(_announcements);
  List<RtActivity> get activities => List.unmodifiable(_activities);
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

  // Metrik Warga
  int get totalHouseholds => _residents.length;
  int get totalPopulation =>
      _residents.fold(0, (sum, r) => sum + r.familyMembers);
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

  // Metrik Keuangan Ter-rekonsiliasi
  int get decemberIncome => _transactions
      .where((t) => t.monthKey == AppConstants.currentMonthKey && t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  int get decemberExpense => _transactions
      .where((t) => t.monthKey == AppConstants.currentMonthKey && !t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  int get decemberExpenseCount => _transactions
      .where((t) => t.monthKey == AppConstants.currentMonthKey && !t.isIncome)
      .length;

  int get decemberDuesTarget =>
      totalHouseholds * AppConstants.monthlyDuesAmount;

  int get novemberClosingBalance {
    if (_historicalRecaps.isEmpty) return 17300000;
    return _historicalRecaps.last.closingBalance;
  }

  int get currentCashBalance =>
      novemberClosingBalance + decemberIncome - decemberExpense;

  List<MonthlyRecap> get annualRecaps {
    return [
      ..._historicalRecaps,
      MonthlyRecap(
        monthIndex: 12,
        monthKey: AppConstants.currentMonthKey,
        monthName: 'Desember (berjalan)',
        openingBalance: novemberClosingBalance,
        income: decemberIncome,
        expense: decemberExpense,
        paidHouseholds: paidResidentsDecember.length,
        totalHouseholds: totalHouseholds,
        isOngoing: true,
      ),
    ];
  }

  int get totalAnnualIncome => annualRecaps.fold(0, (sum, m) => sum + m.income);
  int get totalAnnualExpense =>
      annualRecaps.fold(0, (sum, m) => sum + m.expense);

  List<RtActivity> get upcomingActivities => _activities
      .where((a) => !a.date.isBefore(DateTime(2026, 12, 10)))
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  PatrolSchedule get tonightPatrol {
    if (_patrolSchedules.isEmpty) {
      return const PatrolSchedule(
        id: 'default',
        dayName: 'Kamis',
        dateLabel: '10 Des',
        officers: ['Rudi Hartono', 'Joko Susilo', 'Hendra Wijaya'],
        status: PatrolStatus.tonight,
      );
    }
    return _patrolSchedules.firstWhere(
      (s) => s.status == PatrolStatus.tonight,
      orElse: () => _patrolSchedules.first,
    );
  }

  // ===========================================================================
  // AUTENTIKASI & SINKRONISASI BACKEND
  // ===========================================================================

  Future<String?> loginWithCredentials({
    required String identifier,
    required String password,
  }) async {
    try {
      final res = await apiService.post('/auth/login', {
        'identifier': identifier,
        'password': password,
      });

      apiService.setToken(res['token']?.toString());
      final userJson = res['user'] as JsonMap;

      _currentUser = UserAccount(
        id: userJson['id'].toString(),
        name: userJson['name'].toString(),
        roleLabel: userJson['roleLabel'].toString(),
        email: userJson['email']?.toString() ?? '',
        phone: userJson['phone'].toString(),
        role: userJson['role'] == 'admin' ? UserRole.admin : UserRole.resident,
        residentId: userJson['residentId']?.toString(),
      );

      await syncAllFromBackend();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal terhubung ke server backend. Pastikan server Node.js aktif.';
    }
  }

  Future<String?> loginAsDemoResident() {
    return loginWithCredentials(
      identifier: 'budi@rukunq.id',
      password: 'rukunq2026',
    );
  }

  void logout() {
    apiService.setToken(null);
    _currentUser = null;
    notifyListeners();
  }

  Future<void> syncAllFromBackend() async {
    if (apiService.authToken == null) return;
    _isSyncing = true;
    notifyListeners();

    try {
      final results = await Future.wait<JsonMap>([
        apiService.get('/residents'),
        apiService.get('/finance/transactions'),
        apiService.get('/finance/summary'),
        apiService.get('/announcements'),
        apiService.get('/activities'),
        apiService.get('/patrol'),
      ]);

      // 1. Residents
      final resList = results[0]['residents'] as List<dynamic>? ?? [];
      _residents = resList.map((raw) {
        final m = raw as JsonMap;
        final duesList = m['duesRecords'] as List<dynamic>? ?? [];
        final paidMap = <String, bool>{};
        final paidDateMap = <String, DateTime>{};
        final paidMethodMap = <String, String>{};

        for (final d in duesList) {
          final dm = d as JsonMap;
          final key = dm['monthKey'].toString();
          final isPaid = dm['isPaid'] == true;
          paidMap[key] = isPaid;
          if (isPaid && dm['paidAt'] != null) {
            paidDateMap[key] = DateTime.parse(dm['paidAt'].toString());
          }
          if (dm['paymentMethod'] != null) {
            paidMethodMap[key] = dm['paymentMethod'].toString();
          }
        }

        return Resident(
          id: m['id'].toString(),
          name: m['name'].toString(),
          block: m['block'].toString(),
          houseNumber: m['houseNumber'].toString(),
          phone: m['phone'].toString(),
          familyMembers: (m['familyMembers'] as num).toInt(),
          isAccountActive: m['isAccountActive'] == true,
          duesPaidByMonth: paidMap,
          duesPaidDateByMonth: paidDateMap,
          duesPaymentMethodByMonth: paidMethodMap,
        );
      }).toList();

      // 2. Transactions
      final txList = results[1]['transactions'] as List<dynamic>? ?? [];
      _transactions = txList.map((raw) {
        final m = raw as JsonMap;
        final resObj = m['resident'] as JsonMap?;
        return CashTransaction(
          id: m['id'].toString(),
          referenceNumber: m['referenceNumber'].toString(),
          date: DateTime.parse(m['date'].toString()),
          description: m['description'].toString(),
          type: m['type'] == 'income'
              ? TransactionType.income
              : TransactionType.expense,
          amount: (m['amount'] as num).toInt(),
          monthKey: m['monthKey'].toString(),
          monthLabel: m['monthLabel'].toString(),
          paymentMethod: m['paymentMethod']?.toString() ?? 'Tunai',
          residentId: m['residentId']?.toString(),
          residentName: resObj?['name']?.toString(),
          residentAddress: resObj != null
              ? '${resObj['block']} No. ${resObj['houseNumber']}'
              : null,
        );
      }).toList();

      // 3. Historical Recaps (Jan - Nov)
      final recapList = results[2]['annualRecaps'] as List<dynamic>? ?? [];
      _historicalRecaps = recapList
          .where((r) => (r as JsonMap)['isOngoing'] != true)
          .map((raw) {
        final m = raw as JsonMap;
        return MonthlyRecap(
          monthIndex: (m['monthIndex'] as num).toInt(),
          monthKey: m['monthKey'].toString(),
          monthName: m['monthName'].toString(),
          openingBalance: (m['openingBalance'] as num).toInt(),
          income: (m['income'] as num).toInt(),
          expense: (m['expense'] as num).toInt(),
          paidHouseholds: (m['paidHouseholds'] as num).toInt(),
          totalHouseholds: (m['totalHouseholds'] as num).toInt(),
        );
      }).toList();

      // 4. Announcements
      final annList = results[3]['announcements'] as List<dynamic>? ?? [];
      _announcements = annList.map((raw) {
        final m = raw as JsonMap;
        return Announcement(
          id: m['id'].toString(),
          title: m['title'].toString(),
          category: m['category'].toString(),
          content: m['content'].toString(),
          isImportant: m['isImportant'] == true,
          author: m['author']?.toString() ?? 'Pengurus RT',
          createdAt: DateTime.parse(m['createdAt'].toString()),
        );
      }).toList();

      // 5. Activities & Attendances
      final actList = results[4]['activities'] as List<dynamic>? ?? [];
      final loadedActivities = <RtActivity>[];
      final loadedAttendances = <AttendanceRecord>[];
      _activityBaseOffsets.clear();

      for (final raw in actList) {
        final m = raw as JsonMap;
        final actId = m['id'].toString();
        _activityBaseOffsets[actId] = (m['baseOffset'] as num?)?.toInt() ?? 0;

        loadedActivities.add(
          RtActivity(
            id: actId,
            title: m['title'].toString(),
            category: m['category'].toString(),
            date: DateTime.parse(m['date'].toString()),
            timeRange: m['timeRange'].toString(),
            location: m['location'].toString(),
            description: m['description']?.toString() ?? '',
          ),
        );

        final attList = m['attendances'] as List<dynamic>? ?? [];
        for (final aRaw in attList) {
          final am = aRaw as JsonMap;
          loadedAttendances.add(
            AttendanceRecord(
              id: am['id'].toString(),
              activityId: actId,
              residentId: am['residentId']?.toString(),
              residentName: am['residentName'].toString(),
              houseAddress: am['houseAddress'].toString(),
              checkInTime: am['checkInTime'].toString(),
            ),
          );
        }
      }
      _activities = loadedActivities;
      _attendances = loadedAttendances;

      // 6. Patrol Schedules
      final patList = results[5]['schedules'] as List<dynamic>? ?? [];
      _patrolSchedules = patList.map((raw) {
        final m = raw as JsonMap;
        final statusStr = m['status'].toString();
        final status = statusStr == 'completed'
            ? PatrolStatus.completed
            : (statusStr == 'tonight'
                ? PatrolStatus.tonight
                : PatrolStatus.scheduled);
        return PatrolSchedule(
          id: m['id'].toString(),
          dayName: m['dayName'].toString(),
          dateLabel: m['dateLabel'].toString(),
          officers: (m['officers'] as List<dynamic>)
              .map((e) => e.toString())
              .toList(),
          status: status,
        );
      }).toList();
      _patrolNotice = results[5]['notice']?.toString() ?? '';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // AKSI MUTASI DATA TERHUBUNG KE BACKEND
  // ===========================================================================

  Future<CashTransaction> recordDuesPayment({
    required String residentId,
    required int amount,
    required String monthKey,
    required String monthLabel,
    required String paymentMethod,
    String? customNote,
  }) async {
    final isAdmin = _currentUser?.role == UserRole.admin;
    final res = isAdmin
        ? await apiService.post('/finance/payments/manual', {
            'residentId': residentId,
            'amount': amount,
            'monthKey': monthKey,
            'monthLabel': monthLabel,
            'note': customNote,
          })
        : await apiService.post('/payments/checkout', {
            'residentId': residentId,
            'amount': amount,
            'monthKey': monthKey,
            'monthLabel': monthLabel,
            'paymentMethod': paymentMethod,
          });

    await syncAllFromBackend();

    final txData = res['transaction'] as JsonMap;
    final resident = _residents.firstWhere((r) => r.id == residentId);

    return CashTransaction(
      id: txData['id'].toString(),
      referenceNumber: txData['referenceNumber'].toString(),
      date: DateTime.parse(txData['date'].toString()),
      description: txData['description'].toString(),
      type: TransactionType.income,
      amount: (txData['amount'] as num).toInt(),
      monthKey: monthKey,
      monthLabel: monthLabel,
      paymentMethod: paymentMethod,
      residentId: resident.id,
      residentName: resident.name,
      residentAddress: resident.fullAddress,
    );
  }

  Future<void> sendDuesReminderToUnpaid() async {
    final phones = unpaidResidentsDecember.map((r) => r.phone).toList();
    final res = await whatsAppService.sendBulkDuesReminder(
      phoneNumbers: phones,
      monthLabel: AppConstants.currentMonthLabel,
    );
    _reminderSentThisMonth = res.success;
    _lastReminderCount = res.recipientCount;
    notifyListeners();
  }

  Future<void> addResident({
    required String name,
    required String block,
    required String houseNumber,
    required String phone,
    required int familyMembers,
  }) async {
    await apiService.post('/residents', {
      'name': name,
      'block': block,
      'houseNumber': houseNumber,
      'phone': phone,
      'familyMembers': familyMembers,
    });
    await syncAllFromBackend();
  }

  Future<void> addAnnouncement({
    required String title,
    required String category,
    required String content,
    required bool isImportant,
  }) async {
    await apiService.post('/announcements', {
      'title': title,
      'category': category,
      'content': content,
      'isImportant': isImportant,
    });
    await syncAllFromBackend();
  }

  Future<void> addActivity({
    required String title,
    required String category,
    required DateTime date,
    required String timeRange,
    required String location,
    required String description,
  }) async {
    await apiService.post('/activities', {
      'title': title,
      'category': category,
      'date': date.toIso8601String(),
      'timeRange': timeRange,
      'location': location,
      'description': description,
    });
    await syncAllFromBackend();
  }

  Future<void> updatePatrolNoticeAndAnnounce(String newNotice) async {
    await apiService.put('/patrol/notice', {'notice': newNotice});
    await syncAllFromBackend();
  }

  // Absensi Kegiatan
  List<AttendanceRecord> attendancesForActivity(String activityId) =>
      _attendances.where((a) => a.activityId == activityId).toList();

  bool hasResidentAttended(String activityId, String residentId) =>
      _attendances.any(
        (a) => a.activityId == activityId && a.residentId == residentId,
      );

  int presentCountForActivity(String activityId) {
    final offset = _activityBaseOffsets[activityId] ?? 0;
    final total = attendancesForActivity(activityId).length + offset;
    return total > totalHouseholds ? totalHouseholds : total;
  }

  int absentCountForActivity(String activityId) {
    final absent = totalHouseholds - presentCountForActivity(activityId);
    return absent < 0 ? 0 : absent;
  }

  Future<void> addAttendance({
    required String activityId,
    String? residentId,
    required String residentName,
    required String houseAddress,
  }) async {
    await apiService.post('/activities/$activityId/attendance', {
      'residentId': residentId,
      'residentName': residentName,
      'houseAddress': houseAddress,
    });
    await syncAllFromBackend();
  }

  Future<void> removeAttendance(String attendanceId) async {
    await apiService.delete('/activities/attendance/$attendanceId');
    await syncAllFromBackend();
  }
}
