import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:acis/main.dart';

Finder findHugeIcon(List<List<dynamic>> iconData) {
  return find.byWidgetPredicate(
    (widget) => widget is HugeIcon && widget.icon == iconData,
  );
}

void main() {
  testWidgets('E-Wallet Dashboard renders all sections and toggles balance', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();

    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Zachary Alpiana 👋'), findsOneWidget);

    expect(find.text('Rupiah Indonesia'), findsOneWidget);
    expect(find.text('Saldo Tersedia'), findsOneWidget);
    expect(find.text('1.503.000'), findsOneWidget);
    expect(find.text('Isi Saldo'), findsOneWidget);
    expect(find.text('Pengeluaran Bulanan'), findsOneWidget);
    expect(find.text('Rp 4.000.000'), findsOneWidget);
    expect(find.text('Tersimpan'), findsOneWidget);
    expect(find.text('Rp 2.000.000'), findsOneWidget);

    expect(find.text('Akses Cepat'), findsOneWidget);
    expect(find.text('Kirim'), findsOneWidget);
    expect(find.text('Terima'), findsOneWidget);
    expect(find.text('Tarik Tunai'), findsOneWidget);
    expect(find.text('Bayar Tagihan'), findsOneWidget);

    expect(find.text('Transaksi Terbaru'), findsOneWidget);
    expect(find.text('Lihat Semua'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsOneWidget);
    expect(find.text('-Rp 45.000'), findsOneWidget);
    expect(find.text('Freelance Desain UI'), findsOneWidget);
    expect(find.text('+Rp 2.500.000'), findsOneWidget);
    expect(find.text('GoRide ke Kantor'), findsOneWidget);
    expect(find.text('-Rp 28.000'), findsOneWidget);

    // Verify category icons from Profile are used in Recent Transaction
    expect(findHugeIcon(HugeIcons.strokeRoundedRestaurant01), findsOneWidget);
    expect(findHugeIcon(HugeIcons.strokeRoundedMoneyReceive01), findsOneWidget);
    expect(findHugeIcon(HugeIcons.strokeRoundedCar01), findsOneWidget);

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Dompet'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    // Toggle balance visibility
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEyeOff));
    await tester.pump();
    expect(find.text('••••••••'), findsOneWidget);
    expect(find.text('1.503.000'), findsNothing);
    expect(findHugeIcon(HugeIcons.strokeRoundedEye), findsOneWidget);

    // Toggle back
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEye));
    await tester.pump();
    expect(find.text('1.503.000'), findsOneWidget);
  });

  testWidgets('Dashboard renders cleanly on tablet and desktop widths', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Zachary Alpiana 👋'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Transaksi Terbaru'), findsOneWidget);
  });

  testWidgets('Transaction History renders, filters, and searches accurately', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();

    // Navigate to Transaksi tab via bottom nav
    await tester.tap(find.text('Transaksi'));
    await tester.pump();

    expect(find.text('Riwayat Transaksi'), findsOneWidget);
    expect(find.text('Total Pemasukan'), findsOneWidget);
    expect(find.text('+Rp 11.500.000'), findsOneWidget);
    expect(find.text('Total Pengeluaran'), findsOneWidget);
    expect(find.text('-Rp 1.400.000'), findsOneWidget);

    // Verify vertical stacking (Total Pengeluaran is below Total Pemasukan)
    final incomeTop = tester.getTopLeft(find.text('Total Pemasukan')).dy;
    final spendingTop = tester.getTopLeft(find.text('Total Pengeluaran')).dy;
    expect(spendingTop, greaterThan(incomeTop));

    expect(find.text('Hari Ini – 15 Agu 2025'), findsOneWidget);
    expect(find.text('Kemarin – 14 Agu 2025'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsOneWidget);
    expect(find.text('Freelance Desain UI'), findsOneWidget);
    expect(find.text('GoRide ke Kantor'), findsOneWidget);
    expect(find.text('Tagihan Listrik PLN'), findsOneWidget);
    expect(find.text('Belanja Tokopedia'), findsOneWidget);
    expect(find.text('Gaji Bulanan'), findsOneWidget);

    // Filter by Bulan (Juli)
    await tester.tap(find.text('Semua Bulan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juli').last);
    await tester.pumpAndSettle();
    expect(find.text('Internet IndiHome'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsNothing);
    expect(find.text('-Rp 375.000'), findsNWidgets(2));

    // Reset Bulan & Filter by Tahun (2024)
    await tester.tap(find.text('Juli'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua Bulan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua Tahun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024').last);
    await tester.pumpAndSettle();
    expect(find.text('Bonus Akhir Tahun'), findsOneWidget);
    expect(find.text('+Rp 3.000.000'), findsNWidgets(2));

    // Reset Tahun to Semua Tahun
    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua Tahun').last);
    await tester.pumpAndSettle();

    // Filter by Pemasukan
    await tester.tap(find.text('Pemasukan'));
    await tester.pump();
    expect(find.text('Freelance Desain UI'), findsOneWidget);
    expect(find.text('Gaji Bulanan'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsNothing);
    expect(find.text('Tagihan Listrik PLN'), findsNothing);

    // Filter by Pengeluaran
    await tester.tap(find.text('Pengeluaran'));
    await tester.pump();
    expect(find.text('Freelance Desain UI'), findsNothing);
    expect(find.text('Kopi Kenangan'), findsOneWidget);
    expect(find.text('Tagihan Listrik PLN'), findsOneWidget);

    // Reset to Semua and test search by category name
    await tester.tap(find.text('Semua'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'makanan');
    await tester.pump();
    expect(find.text('Kopi Kenangan'), findsOneWidget);
    expect(find.text('Makan Siang Warteg'), findsOneWidget);
    expect(find.text('Freelance Desain UI'), findsNothing);
    expect(find.text('Kemarin – 14 Agu 2025'), findsNothing);

    // Empty state
    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pump();
    expect(find.text('Tidak ada transaksi yang sesuai filter.'), findsOneWidget);
  });

  testWidgets('Transaction History renders cleanly on tablet and desktop', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    await tester.tap(find.text('Lihat Semua'));
    await tester.pump();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);
  });

  testWidgets('My Wallet renders idn_finlogos and toggles all balances', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();

    await tester.tap(find.text('Dompet'));
    await tester.pump();

    expect(find.text('Dompet Saya'), findsOneWidget);
    expect(find.text('Rupiah Indonesia'), findsOneWidget);
    expect(find.text('Total Saldo Gabungan'), findsOneWidget);
    expect(find.text('24.253.000'), findsOneWidget);
    expect(find.text('Tambah Akun'), findsOneWidget);
    expect(find.text('Akun Terhubung'), findsOneWidget);
    expect(find.text('6 Akun'), findsOneWidget);

    expect(find.text('Uang Tunai'), findsOneWidget);
    expect(find.text('Kas Tunai – Dompet Fisik'), findsOneWidget);
    expect(find.bySemanticsLabel('QRIS'), findsOneWidget);
    expect(find.text('Rp 1.503.000'), findsOneWidget);
    expect(find.text('SeaBank'), findsOneWidget);
    expect(find.text('Rp 6.450.000'), findsOneWidget);
    expect(find.text('Bank Central Asia'), findsOneWidget);
    expect(find.text('Rp 9.800.000'), findsOneWidget);
    expect(find.text('Bank Mandiri'), findsOneWidget);
    expect(find.text('Rp 4.200.000'), findsOneWidget);
    expect(find.text('Bank Jago'), findsOneWidget);
    expect(find.text('Rp 1.650.000'), findsOneWidget);
    expect(find.text('GoPay'), findsOneWidget);
    expect(find.text('Rp 650.000'), findsOneWidget);

    // All 6 wallet logos (including Uang Tunai / Bank Indonesia) from idn_finlogos
    expect(
      find.byWidgetPredicate(
        (w) => w is SvgPicture && w.bytesLoader is SvgAssetLoader,
      ),
      findsNWidgets(6),
    );

    // Toggle balance visibility for total & all 6 wallets
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEyeOff));
    await tester.pump();
    expect(findHugeIcon(HugeIcons.strokeRoundedEye), findsOneWidget);
    expect(find.text('24.253.000'), findsNothing);
    expect(find.text('•••••••'), findsOneWidget);
    expect(find.text('Rp •••••••'), findsNWidgets(6));

    // Toggle back
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEye));
    await tester.pump();
    expect(find.text('24.253.000'), findsOneWidget);
    expect(find.text('Rp 1.503.000'), findsOneWidget);
  });

  testWidgets('My Wallet renders cleanly on tablet and desktop widths', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    await tester.tap(find.text('Dompet'));
    await tester.pump();
    expect(find.text('Akun Terhubung'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Akun Terhubung'), findsOneWidget);
  });

  testWidgets('Profile screen renders all sections and triggers backup', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();

    await tester.tap(find.text('Profil'));
    await tester.pump();

    expect(find.text('Zachary Alpiana'), findsOneWidget);
    expect(find.text('zachary.alpiana@email.com'), findsOneWidget);
    expect(find.text('Ubah'), findsOneWidget);

    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Tambah'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Transportasi'), findsOneWidget);
    expect(find.text('Tagihan'), findsOneWidget);
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);

    expect(find.text('Cadangan Data'), findsOneWidget);
    expect(find.text('Cadangan Cloud & Lokal'), findsOneWidget);
    expect(
      find.text('Terakhir dibackup: Hari ini, 10:30 WIB'),
      findsOneWidget,
    );
    expect(find.text('Tersinkron'), findsOneWidget);
    expect(find.text('Cadangkan Sekarang'), findsOneWidget);
    expect(find.text('Pulihkan Data'), findsOneWidget);

    await tester.ensureVisible(find.text('Cadangkan Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadangkan Sekarang'));
    await tester.pump();

    expect(
      find.text('Terakhir dibackup: Hari ini, 10:30 WIB'),
      findsNothing,
    );
    expect(find.textContaining('Terakhir dibackup: Baru saja,'), findsOneWidget);
  });

  testWidgets('Profile renders cleanly on tablet and desktop widths', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    await tester.tap(find.text('Profil'));
    await tester.pump();
    expect(find.text('Cadangan Data'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Cadangan Data'), findsOneWidget);
  });
}
