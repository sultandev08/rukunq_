import '../models/activity_model.dart';
import '../models/announcement_model.dart';
import '../models/attendance_model.dart';
import '../models/monthly_recap_model.dart';
import '../models/patrol_model.dart';
import '../models/resident_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

class SeedData {
  SeedData._();

  static const UserAccount adminUser = UserAccount(
    id: 'usr-admin-1',
    name: 'Slamet Riyadi',
    roleLabel: 'Ketua RT',
    email: 'admin@rukunq.id',
    phone: '0812-3456-7890',
    role: UserRole.admin,
    address: 'Balai Warga RT 05',
  );

  static const UserAccount demoResidentUser = UserAccount(
    id: 'usr-res-3',
    name: 'Budi Santoso',
    roleLabel: 'Warga',
    email: 'budi@rukunq.id',
    phone: '0812-9087-7890',
    role: UserRole.resident,
    residentId: 'res-03',
    address: 'Blok A No. 3',
  );

  /// 52 Kepala Keluarga RT 05/RW 03:
  /// - Total jiwa: 187 orang (rata-rata 3,6 per KK)
  /// - Akun aktif: 47 KK (5 belum pernah masuk)
  /// - Iuran Desember 2026: 38 Lunas (Rp 1.900.000), 14 Belum Bayar
  static List<Resident> buildResidents() {
    final baseHistoryPaid = <String, bool>{
      '2026-09': true,
      '2026-10': true,
      '2026-11': true,
    };

    final namedResidents = <Resident>[
      Resident(
        id: 'res-01',
        name: 'Rudi Hartono',
        block: 'Blok A',
        houseNumber: '1',
        phone: '0812-3456-1001',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 9, 10, 15)},
        duesPaymentMethodByMonth: const {'2026-12': 'Tunai'},
      ),
      Resident(
        id: 'res-02',
        name: 'Joko Susilo',
        block: 'Blok A',
        houseNumber: '2',
        phone: '0813-2211-0482',
        familyMembers: 3,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 8, 17, 20)},
        duesPaymentMethodByMonth: const {'2026-12': 'QRIS'},
      ),
      Resident(
        id: 'res-03',
        name: 'Budi Santoso',
        block: 'Blok A',
        houseNumber: '3',
        phone: '0812-9087-7890',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': false},
        duesPaidDateByMonth: const {},
        duesPaymentMethodByMonth: const {},
      ),
      Resident(
        id: 'res-04',
        name: 'Siti Rahayu',
        block: 'Blok A',
        houseNumber: '5',
        phone: '0812-7788-9900',
        familyMembers: 5,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': false},
        duesPaidDateByMonth: const {},
        duesPaymentMethodByMonth: const {},
      ),
      Resident(
        id: 'res-05',
        name: 'Hendra Wijaya',
        block: 'Blok B',
        houseNumber: '1',
        phone: '0821-4455-6677',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 6, 19, 10)},
        duesPaymentMethodByMonth: const {'2026-12': 'E-Bank BCA'},
      ),
      Resident(
        id: 'res-06',
        name: 'Agus Prabowo',
        block: 'Blok B',
        houseNumber: '2',
        phone: '0813-6600-1122',
        familyMembers: 2,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': false},
        duesPaidDateByMonth: const {},
        duesPaymentMethodByMonth: const {},
      ),
      Resident(
        id: 'res-07',
        name: 'Dian Pratiwi',
        block: 'Blok B',
        houseNumber: '4',
        phone: '0857-1020-3344',
        familyMembers: 3,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 3, 14, 0)},
        duesPaymentMethodByMonth: const {'2026-12': 'GoPay'},
      ),
      Resident(
        id: 'res-08',
        name: 'Wahyu Nugroho',
        block: 'Blok B',
        houseNumber: '5',
        phone: '0852-3300-9988',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 5, 16, 40)},
        duesPaymentMethodByMonth: const {'2026-12': 'Tunai'},
      ),
      Resident(
        id: 'res-09',
        name: 'Ratna Sari',
        block: 'Blok B',
        houseNumber: '6',
        phone: '0812-8811-2233',
        familyMembers: 3,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 2, 11, 30)},
        duesPaymentMethodByMonth: const {'2026-12': 'QRIS'},
      ),
      Resident(
        id: 'res-10',
        name: 'Dewi Lestari',
        block: 'Blok B',
        houseNumber: '7',
        phone: '0819-4422-7788',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': false},
        duesPaidDateByMonth: const {},
        duesPaymentMethodByMonth: const {},
      ),
      Resident(
        id: 'res-11',
        name: 'Eko Prasetyo',
        block: 'Blok C',
        houseNumber: '2',
        phone: '0813-5544-3322',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 1, 9, 45)},
        duesPaymentMethodByMonth: const {'2026-12': 'Tunai'},
      ),
      Resident(
        id: 'res-12',
        name: 'Bayu Saputra',
        block: 'Blok C',
        houseNumber: '4',
        phone: '0822-7766-5544',
        familyMembers: 3,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 4, 18, 20)},
        duesPaymentMethodByMonth: const {'2026-12': 'DANA'},
      ),
      Resident(
        id: 'res-13',
        name: 'Taufik Hidayat',
        block: 'Blok C',
        houseNumber: '5',
        phone: '0812-6655-4433',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 5, 13, 15)},
        duesPaymentMethodByMonth: const {'2026-12': 'Tunai'},
      ),
      Resident(
        id: 'res-14',
        name: 'Slamet Riyadi',
        block: 'Blok A',
        houseNumber: '12',
        phone: '0812-3456-7890',
        familyMembers: 4,
        isAccountActive: true,
        duesPaidByMonth: {...baseHistoryPaid, '2026-12': true},
        duesPaidDateByMonth: {'2026-12': DateTime(2026, 12, 1, 8, 30)},
        duesPaymentMethodByMonth: const {'2026-12': 'Tunai'},
      ),
    ];

    // Sisa 38 KK (total 52 KK):
    // Named sudah memiliki: 10 Lunas, 4 Belum Bayar, total jiwa = 51.
    // Maka sisa 38 KK terdiri dari: 28 Lunas, 10 Belum Bayar, 33 akun aktif (5 belum aktif),
    // total jiwa = 187 - 51 = 136 jiwa (22 KK x 4 jiwa + 16 KK x 3 jiwa = 88 + 48 = 136).
    final extraNames = <String>[
      'Ahmad Fauzi', 'Sri Wahyuni', 'Bambang Hermanto', 'Endang Susilowati',
      'Teguh Santoso', 'Lilis Suryani', 'Arif Rahman', 'Yuli Astuti',
      'Fajar Ramadhan', 'Ningsih Kurnia', 'Dedi Supriyadi', 'Maya Puspita',
      'Heri Gunawan', 'Rina Marlina', 'Kurniawan Adi', 'Fitri Handayani',
      'Suryo Utomo', 'Wulan Dari', 'Prasetyo Wibowo', 'Indah Permata',
      'Mulyono Jaya', 'Sulastri Dewi', 'Cahyo Purnomo', 'Kartika Sari',
      'Andi Wijaya', 'Novianti Putri', 'Gatot Subroto', 'Siska Amelia',
      'Sigit Purnama', 'Lestari Ningrum', 'Irfan Hakim', 'Ani Kusuma',
      'Yanto Basuki', 'Mega Utami', 'Darmawan Putra', 'Sari Rahmawati',
      'Purnomo Aji', 'Tri Wahyudi',
    ];

    final blocks = ['Blok A', 'Blok B', 'Blok C', 'Blok D'];
    for (int i = 0; i < extraNames.length; i++) {
      final isPaidDec = i < 28; // 10 + 28 = 38 Lunas; 4 + 10 = 14 Belum Bayar
      final isActive = i < 33; // 14 + 33 = 47 Akun Aktif; 5 belum aktif
      final members = i < 22 ? 4 : 3;
      final block = blocks[i % blocks.length];
      final houseNo = '${10 + i}';
      final dayPaid = (i % 9) + 1;

      namedResidents.add(
        Resident(
          id: 'res-${(15 + i).toString().padLeft(2, '0')}',
          name: extraNames[i],
          block: block,
          houseNumber: houseNo,
          phone: '0812-5500-${(1000 + i).toString()}',
          familyMembers: members,
          isAccountActive: isActive,
          duesPaidByMonth: {...baseHistoryPaid, '2026-12': isPaidDec},
          duesPaidDateByMonth: isPaidDec
              ? {'2026-12': DateTime(2026, 12, dayPaid, 10 + (i % 8), 15)}
              : const {},
          duesPaymentMethodByMonth:
              isPaidDec ? const {'2026-12': 'Tunai'} : const {},
        ),
      );
    }

    return namedResidents;
  }

  /// Transaksi Desember 2026 (41 transaksi):
  /// - 38 pemasukan iuran x Rp 50.000 = Rp 1.900.000
  /// - 3 pengeluaran = Rp 250.000 + Rp 300.000 + Rp 200.000 = Rp 750.000
  static List<CashTransaction> buildDecemberTransactions(
      List<Resident> residents) {
    final List<CashTransaction> list = [
      CashTransaction(
        id: 'tx-exp-01',
        referenceNumber: 'RKQ-20261207-000101',
        date: DateTime(2026, 12, 7, 15, 30),
        description: 'Pembelian lampu pos ronda',
        type: TransactionType.expense,
        amount: 250000,
        monthKey: '2026-12',
        monthLabel: 'Desember 2026',
        paymentMethod: 'Kas Tunai',
      ),
      CashTransaction(
        id: 'tx-exp-02',
        referenceNumber: 'RKQ-20261204-000102',
        date: DateTime(2026, 12, 4, 19, 00),
        description: 'Konsumsi rapat RT',
        type: TransactionType.expense,
        amount: 300000,
        monthKey: '2026-12',
        monthLabel: 'Desember 2026',
        paymentMethod: 'Kas Tunai',
      ),
      CashTransaction(
        id: 'tx-exp-03',
        referenceNumber: 'RKQ-20261202-000103',
        date: DateTime(2026, 12, 2, 10, 00),
        description: 'Biaya kebersihan lingkungan',
        type: TransactionType.expense,
        amount: 200000,
        monthKey: '2026-12',
        monthLabel: 'Desember 2026',
        paymentMethod: 'Kas Tunai',
      ),
    ];

    int seq = 200;
    for (final r in residents) {
      if (r.isPaidForMonth('2026-12')) {
        final date =
            r.paidDateForMonth('2026-12') ?? DateTime(2026, 12, 1, 9, 0);
        list.add(
          CashTransaction(
            id: 'tx-inc-$seq',
            referenceNumber: 'RKQ-202612-${seq.toString().padLeft(4, '0')}',
            date: date,
            description: 'Iuran kas Desember - ${r.name}',
            type: TransactionType.income,
            amount: 50000,
            monthKey: '2026-12',
            monthLabel: 'Desember 2026',
            residentId: r.id,
            residentName: r.name,
            residentAddress: r.fullAddress,
            paymentMethod: r.paymentMethodForMonth('2026-12') ?? 'Tunai',
          ),
        );
        seq++;
      }
    }

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Data Historis Januari–November 2026 sesuai halaman 15 & 33 PDF.
  /// Saldo akhir November 2026 = Rp 17.300.000.
  static List<MonthlyRecap> buildHistoricalRecapsJanToNov() {
    return const [
      MonthlyRecap(
        monthIndex: 1,
        monthKey: '2026-01',
        monthName: 'Januari',
        openingBalance: 1500000,
        income: 2400000,
        expense: 1050000,
        paidHouseholds: 48,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 2,
        monthKey: '2026-02',
        monthName: 'Februari',
        openingBalance: 2850000,
        income: 2450000,
        expense: 1050000,
        paidHouseholds: 49,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 3,
        monthKey: '2026-03',
        monthName: 'Maret',
        openingBalance: 4250000,
        income: 2500000,
        expense: 1000000,
        paidHouseholds: 50,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 4,
        monthKey: '2026-04',
        monthName: 'April',
        openingBalance: 5750000,
        income: 2450000,
        expense: 1150000,
        paidHouseholds: 49,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 5,
        monthKey: '2026-05',
        monthName: 'Mei',
        openingBalance: 7050000,
        income: 2500000,
        expense: 950000,
        paidHouseholds: 50,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 6,
        monthKey: '2026-06',
        monthName: 'Juni',
        openingBalance: 8600000,
        income: 2450000,
        expense: 1000000,
        paidHouseholds: 49,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 7,
        monthKey: '2026-07',
        monthName: 'Juli',
        openingBalance: 10050000,
        income: 2500000,
        expense: 1000000,
        paidHouseholds: 50,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 8,
        monthKey: '2026-08',
        monthName: 'Agustus',
        openingBalance: 11550000,
        income: 2550000,
        expense: 800000,
        paidHouseholds: 51,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 9,
        monthKey: '2026-09',
        monthName: 'September',
        openingBalance: 13300000,
        income: 2400000,
        expense: 1250000,
        paidHouseholds: 48,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 10,
        monthKey: '2026-10',
        monthName: 'Oktober',
        openingBalance: 14450000,
        income: 2500000,
        expense: 900000,
        paidHouseholds: 50,
        totalHouseholds: 52,
      ),
      MonthlyRecap(
        monthIndex: 11,
        monthKey: '2026-11',
        monthName: 'November',
        openingBalance: 16050000,
        income: 2450000,
        expense: 1200000,
        paidHouseholds: 49,
        totalHouseholds: 52,
      ),
    ];
  }

  static List<Announcement> buildAnnouncements() {
    return [
      Announcement(
        id: 'ann-01',
        title: 'Pembayaran kas Desember ditutup 15 Desember',
        category: 'Penting',
        content:
            'Mohon warga yang belum membayar segera menyetor iuran Rp 50.000 kepada bendahara RT atau melalui aplikasi RukunQ sebelum 15 Desember.',
        isImportant: true,
        author: 'Pengurus RT',
        createdAt: DateTime(2026, 12, 8),
      ),
      Announcement(
        id: 'ann-02',
        title: 'Jadwal kerja bakti 12 Desember',
        category: 'Kegiatan',
        content:
            'Kerja bakti dimulai pukul 07.00 di Lapangan RT 05. Bawa sapu, cangkul, atau kantong sampah.',
        isImportant: false,
        author: 'Pengurus RT',
        createdAt: DateTime(2026, 12, 7),
      ),
      Announcement(
        id: 'ann-03',
        title: 'Laporan kas November sudah tersedia',
        category: 'Keuangan',
        content:
            'Saldo akhir November Rp 17.300.000. Rincian dapat dilihat pada menu Saldo Kas.',
        isImportant: false,
        author: 'Pengurus RT',
        createdAt: DateTime(2026, 12, 2),
      ),
      Announcement(
        id: 'ann-04',
        title: 'Perubahan jadwal ronda minggu ketiga',
        category: 'Info',
        content:
            'Giliran ronda Blok B digeser ke hari Sabtu karena ada hajatan warga.',
        isImportant: false,
        author: 'Pengurus RT',
        createdAt: DateTime(2026, 11, 30),
      ),
    ];
  }

  static List<RtActivity> buildActivities() {
    return [
      RtActivity(
        id: 'act-01',
        title: 'Senam Pagi Warga',
        category: 'Sosial',
        date: DateTime(2026, 12, 5),
        timeRange: '06.30–08.00 WIB',
        location: 'Lapangan RT 05',
        description: 'Senam sehat rutin bersama seluruh warga RT 05.',
      ),
      RtActivity(
        id: 'act-02',
        title: 'Kerja Bakti Lingkungan',
        category: 'Kerja Bakti',
        date: DateTime(2026, 12, 12),
        timeRange: '07.00–10.00 WIB',
        location: 'Lapangan RT 05',
        description:
            'Membersihkan selokan dan merapikan taman lingkungan. Warga membawa peralatan masing-masing.',
      ),
      RtActivity(
        id: 'act-03',
        title: 'Rapat RT Bulanan',
        category: 'Rapat RT',
        date: DateTime(2026, 12, 20),
        timeRange: '19.30–21.30 WIB',
        location: 'Balai Warga',
        description:
            'Evaluasi kas akhir tahun, rencana kerja 2027, dan koordinasi keamanan lingkungan.',
      ),
      RtActivity(
        id: 'act-04',
        title: 'Santunan Warga',
        category: 'Sosial',
        date: DateTime(2026, 12, 27),
        timeRange: '16.00–18.00 WIB',
        location: 'Rumah Ketua RT',
        description:
            'Penyaluran santunan sosial bulanan bagi warga yang membutuhkan.',
      ),
      RtActivity(
        id: 'act-past-01',
        title: 'Rapat RT Bulanan (Nov)',
        category: 'Rapat RT',
        date: DateTime(2026, 11, 22),
        timeRange: '19.30–21.00 WIB',
        location: 'Balai Warga',
        description: 'Rapat koordinasi bulanan November 2026.',
      ),
      RtActivity(
        id: 'act-past-02',
        title: 'Kerja Bakti Lingkungan (Nov)',
        category: 'Kerja Bakti',
        date: DateTime(2026, 11, 15),
        timeRange: '07.00–10.00 WIB',
        location: 'Lapangan RT 05',
        description: 'Pembersihan saluran air menjelang musim hujan.',
      ),
      RtActivity(
        id: 'act-past-03',
        title: 'Pengajian Warga',
        category: 'Sosial',
        date: DateTime(2026, 11, 8),
        timeRange: '19.30–21.00 WIB',
        location: 'Musala RT',
        description: 'Pengajian rutin bulanan warga RT 05.',
      ),
    ];
  }

  static List<AttendanceRecord> buildAttendances() {
    return const [
      AttendanceRecord(
        id: 'att-01',
        activityId: 'act-past-01',
        residentId: 'res-01',
        residentName: 'Rudi Hartono',
        houseAddress: 'Blok A No. 1',
        checkInTime: '19.28',
      ),
      AttendanceRecord(
        id: 'att-02',
        activityId: 'act-past-01',
        residentId: 'res-02',
        residentName: 'Joko Susilo',
        houseAddress: 'Blok A No. 2',
        checkInTime: '19.31',
      ),
      AttendanceRecord(
        id: 'att-03',
        activityId: 'act-past-01',
        residentId: 'res-03',
        residentName: 'Budi Santoso',
        houseAddress: 'Blok A No. 3',
        checkInTime: '19.34',
      ),
      AttendanceRecord(
        id: 'att-04',
        activityId: 'act-past-01',
        residentId: 'res-05',
        residentName: 'Hendra Wijaya',
        houseAddress: 'Blok B No. 1',
        checkInTime: '19.40',
      ),
      AttendanceRecord(
        id: 'att-05',
        activityId: 'act-past-01',
        residentId: 'res-07',
        residentName: 'Dian Pratiwi',
        houseAddress: 'Blok B No. 4',
        checkInTime: '19.42',
      ),
      AttendanceRecord(
        id: 'att-06',
        activityId: 'act-past-01',
        residentId: 'res-08',
        residentName: 'Wahyu Nugroho',
        houseAddress: 'Blok B No. 5',
        checkInTime: '19.45',
      ),
      AttendanceRecord(
        id: 'att-07',
        activityId: 'act-past-02',
        residentId: 'res-03',
        residentName: 'Budi Santoso',
        houseAddress: 'Blok A No. 3',
        checkInTime: '07.10',
      ),
      AttendanceRecord(
        id: 'att-08',
        activityId: 'act-past-02',
        residentId: 'res-01',
        residentName: 'Rudi Hartono',
        houseAddress: 'Blok A No. 1',
        checkInTime: '07.05',
      ),
    ];
  }

  static List<PatrolSchedule> buildPatrolSchedules() {
    return const [
      PatrolSchedule(
        id: 'pat-01',
        dayName: 'Senin',
        dateLabel: '7 Des',
        officers: ['Eko Prasetyo', 'Wahyu Nugroho', 'Agus Prabowo'],
        status: PatrolStatus.completed,
      ),
      PatrolSchedule(
        id: 'pat-02',
        dayName: 'Selasa',
        dateLabel: '8 Des',
        officers: ['Bayu Saputra', 'Taufik Hidayat', 'Joko Susilo'],
        status: PatrolStatus.completed,
      ),
      PatrolSchedule(
        id: 'pat-03',
        dayName: 'Rabu',
        dateLabel: '9 Des',
        officers: ['Slamet Riyadi', 'Dian Pratiwi', 'Eko Prasetyo'],
        status: PatrolStatus.completed,
      ),
      PatrolSchedule(
        id: 'pat-04',
        dayName: 'Kamis',
        dateLabel: '10 Des',
        officers: ['Rudi Hartono', 'Joko Susilo', 'Hendra Wijaya'],
        status: PatrolStatus.tonight,
      ),
      PatrolSchedule(
        id: 'pat-05',
        dayName: 'Jumat',
        dateLabel: '11 Des',
        officers: ['Budi Santoso', 'Hendra Wijaya'],
        status: PatrolStatus.scheduled,
      ),
      PatrolSchedule(
        id: 'pat-06',
        dayName: 'Sabtu',
        dateLabel: '12 Des',
        officers: ['Agus Prabowo', 'Wahyu Nugroho', 'Eko Prasetyo'],
        status: PatrolStatus.scheduled,
      ),
      PatrolSchedule(
        id: 'pat-07',
        dayName: 'Minggu',
        dateLabel: '13 Des',
        officers: ['Bayu Saputra', 'Taufik Hidayat'],
        status: PatrolStatus.scheduled,
      ),
    ];
  }
}