import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class UserProfileData {
  const UserProfileData({
    required this.name,
    required this.email,
    required this.initials,
    required this.avatarUrl,
  });

  final String name;
  final String email;
  final String initials;
  final String avatarUrl;
}

class CategoryData {
  const CategoryData({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });

  final String id;
  final String name;
  final String type;
  final List<List<dynamic>> icon;
  final Color bgColor;
  final Color fgColor;
}

class WalletTransactionData {
  const WalletTransactionData({
    required this.id,
    required this.title,
    required this.categoryId,
    this.walletId = 'w-cash',
    required this.dateGroup,
    required this.timeLabel,
    required this.amountValue,
    required this.isIncome,
    required this.status,
    required this.month,
    required this.year,
  });

  final String id;
  final String title;
  final String categoryId;
  final String walletId;
  final String dateGroup;
  final String timeLabel;
  final int amountValue;
  final bool isIncome;
  final String status;
  final int month;
  final int year;

  String get formattedAmount {
    final prefix = isIncome ? '+' : '-';
    return '${prefix}Rp ${WalletDummyData.formatIdr(amountValue)}';
  }
}

class ConnectedWalletData {
  const ConnectedWalletData({
    required this.id,
    required this.name,
    required this.accountMasked,
    required this.balanceValue,
    required this.type,
    this.logoSlug,
  });

  final String id;
  final String name;
  final String accountMasked;
  final int balanceValue;
  final String type;
  final String? logoSlug;

  String get formattedBalance => WalletDummyData.formatIdr(balanceValue);
}

class WalletDummyData {
  WalletDummyData._();

  static const String defaultAvatarUrl =
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=150&q=80';

  static const List<String> avatarPresets = [
    defaultAvatarUrl,
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=150&q=80',
    'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=150&q=80',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=150&q=80',
    'initials:1D5C57',
    'initials:5D7334',
    'initials:2563EB',
    'initials:7C3AED',
  ];

  static const UserProfileData userProfile = UserProfileData(
    name: 'Zachary Alpiana',
    email: 'zachary.alpiana@email.com',
    initials: 'ZA',
    avatarUrl: defaultAvatarUrl,
  );

  static const int availableMainBalance = 1503000;
  static const int monthlySpending = 4000000;
  static const int monthlyIncome = 8500000;

  static const Map<int, String> monthNames = {
    1: 'Januari',
    2: 'Februari',
    3: 'Maret',
    4: 'April',
    5: 'Mei',
    6: 'Juni',
    7: 'Juli',
    8: 'Agustus',
    9: 'September',
    10: 'Oktober',
    11: 'November',
    12: 'Desember',
  };

  static const List<CategoryData> categories = [
    CategoryData(
      id: 'makanan',
      name: 'Makanan',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedRestaurant01,
      bgColor: Color(0xFFFFF3EB),
      fgColor: Color(0xFFE66A22),
    ),
    CategoryData(
      id: 'transportasi',
      name: 'Transportasi',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedCar01,
      bgColor: Color(0xFFEBF3FC),
      fgColor: Color(0xFF1C6DD0),
    ),
    CategoryData(
      id: 'tagihan',
      name: 'Tagihan',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedReceipt,
      bgColor: AppColors.spendingBg,
      fgColor: AppColors.spendingIcon,
    ),
    CategoryData(
      id: 'belanja',
      name: 'Belanja',
      type: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedShoppingBag01,
      bgColor: AppColors.savedBg,
      fgColor: AppColors.savedIcon,
    ),
    CategoryData(
      id: 'gaji',
      name: 'Gaji',
      type: 'Pemasukan',
      icon: HugeIcons.strokeRoundedMoneyReceive01,
      bgColor: Color(0xFFEEF4E6),
      fgColor: AppColors.accentOlive,
    ),
    CategoryData(
      id: 'lainnya',
      name: 'Lainnya',
      type: 'Umum',
      icon: HugeIcons.strokeRoundedDashboardSquare01,
      bgColor: Color(0xFFF2F4F3),
      fgColor: AppColors.textQuickLabel,
    ),
  ];

  static CategoryData categoryById(String id) {
    return categories.firstWhere(
      (cat) => cat.id == id,
      orElse: () => categories.last,
    );
  }

  static const List<WalletTransactionData> transactions = [
    WalletTransactionData(
      id: 'tx-1',
      title: 'Kopi Kenangan',
      categoryId: 'makanan',
      dateGroup: 'Hari Ini – 15 Agu 2025',
      timeLabel: '13:30 WIB',
      amountValue: 45000,
      isIncome: false,
      status: 'Keluar',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-2',
      title: 'Freelance Desain UI',
      categoryId: 'gaji',
      dateGroup: 'Hari Ini – 15 Agu 2025',
      timeLabel: '11:40 WIB',
      amountValue: 2500000,
      isIncome: true,
      status: 'Masuk',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-3',
      title: 'GoRide ke Kantor',
      categoryId: 'transportasi',
      dateGroup: 'Hari Ini – 15 Agu 2025',
      timeLabel: '08:45 WIB',
      amountValue: 28000,
      isIncome: false,
      status: 'Keluar',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-4',
      title: 'Tagihan Listrik PLN',
      categoryId: 'tagihan',
      dateGroup: 'Kemarin – 14 Agu 2025',
      timeLabel: '16:15 WIB',
      amountValue: 350000,
      isIncome: false,
      status: 'Keluar',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-5',
      title: 'Belanja Tokopedia',
      categoryId: 'belanja',
      dateGroup: 'Kemarin – 14 Agu 2025',
      timeLabel: '14:20 WIB',
      amountValue: 420000,
      isIncome: false,
      status: 'Keluar',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-6',
      title: 'Gaji Bulanan',
      categoryId: 'gaji',
      dateGroup: 'Kemarin – 14 Agu 2025',
      timeLabel: '09:00 WIB',
      amountValue: 6000000,
      isIncome: true,
      status: 'Masuk',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-7',
      title: 'Makan Siang Warteg',
      categoryId: 'makanan',
      dateGroup: '13 Agu 2025',
      timeLabel: '12:30 WIB',
      amountValue: 32000,
      isIncome: false,
      status: 'Keluar',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-8',
      title: 'Transfer ke Teman',
      categoryId: 'lainnya',
      dateGroup: '13 Agu 2025',
      timeLabel: '19:15 WIB',
      amountValue: 150000,
      isIncome: false,
      status: 'Keluar',
      month: 8,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-9',
      title: 'Internet IndiHome',
      categoryId: 'tagihan',
      dateGroup: '20 Jul 2025',
      timeLabel: '10:15 WIB',
      amountValue: 375000,
      isIncome: false,
      status: 'Keluar',
      month: 7,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-10',
      title: 'Gaji Bulan Juni',
      categoryId: 'gaji',
      dateGroup: '25 Jun 2025',
      timeLabel: '09:00 WIB',
      amountValue: 6000000,
      isIncome: true,
      status: 'Masuk',
      month: 6,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-11',
      title: 'Belanja Bulanan',
      categoryId: 'belanja',
      dateGroup: '18 Jun 2025',
      timeLabel: '16:40 WIB',
      amountValue: 1850000,
      isIncome: false,
      status: 'Keluar',
      month: 6,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-12',
      title: 'Gaji Bulan Mei',
      categoryId: 'gaji',
      dateGroup: '25 Mei 2025',
      timeLabel: '09:00 WIB',
      amountValue: 5800000,
      isIncome: true,
      status: 'Masuk',
      month: 5,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-13',
      title: 'Service Kendaraan',
      categoryId: 'transportasi',
      dateGroup: '12 Mei 2025',
      timeLabel: '11:20 WIB',
      amountValue: 1200000,
      isIncome: false,
      status: 'Keluar',
      month: 5,
      year: 2025,
    ),
    WalletTransactionData(
      id: 'tx-14',
      title: 'Bonus Akhir Tahun',
      categoryId: 'gaji',
      dateGroup: '28 Des 2024',
      timeLabel: '15:00 WIB',
      amountValue: 3000000,
      isIncome: true,
      status: 'Masuk',
      month: 12,
      year: 2024,
    ),
  ];

  static const List<ConnectedWalletData> wallets = [
    ConnectedWalletData(
      id: 'w-cash',
      name: 'Uang Tunai',
      accountMasked: 'Kas Tunai – Dompet Fisik',
      balanceValue: availableMainBalance,
      type: 'Tunai',
    ),
    ConnectedWalletData(
      id: 'w-seabank',
      name: 'SeaBank',
      accountMasked: '•••• •••• 7741',
      balanceValue: 6450000,
      type: 'Bank Digital',
      logoSlug: 'seabank',
    ),
    ConnectedWalletData(
      id: 'w-bca',
      name: 'Bank Central Asia',
      accountMasked: '•••• •••• 3920',
      balanceValue: 9800000,
      type: 'Rekening Bank',
      logoSlug: 'bca',
    ),
    ConnectedWalletData(
      id: 'w-mandiri',
      name: 'Bank Mandiri',
      accountMasked: '•••• •••• 5108',
      balanceValue: 4200000,
      type: 'Rekening Bank',
      logoSlug: 'mandiri',
    ),
    ConnectedWalletData(
      id: 'w-jago',
      name: 'Bank Jago',
      accountMasked: '•••• •••• 8824',
      balanceValue: 1650000,
      type: 'Bank Digital',
      logoSlug: 'jago',
    ),
    ConnectedWalletData(
      id: 'w-gopay',
      name: 'GoPay',
      accountMasked: '0812 •••• 9940',
      balanceValue: 650000,
      type: 'E-Wallet',
      logoSlug: 'gopay',
    ),
  ];

  static int get totalCombinedBalance =>
      wallets.fold(0, (sum, w) => sum + w.balanceValue);

  static String formatIdr(int amount) {
    final str = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}
