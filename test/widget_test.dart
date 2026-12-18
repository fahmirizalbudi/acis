import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:acis/data/wallet_database.dart';
import 'package:acis/data/wallet_store.dart';
import 'package:acis/main.dart';

Finder findHugeIcon(List<List<dynamic>> iconData) {
  return find.byWidgetPredicate(
    (widget) => widget is HugeIcon && widget.icon == iconData,
  );
}

Future<WalletStore> createFreshStore() async {
  final db = WalletDatabase.inMemory();
  final store = WalletStore(database: db);
  await store.init();
  return store;
}

Future<WalletStore> createTestStore() async {
  final db = WalletDatabase.inMemory();
  final store = WalletStore(database: db);
  await store.init();
  await store.restoreDefaultData();
  return store;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('First launch asks for name and email then shows empty states', (
    WidgetTester tester,
  ) async {
    final store = await createFreshStore();
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();

    expect(find.text('Oang'), findsOneWidget);
    expect(find.text('Atur Profil Kamu'), findsOneWidget);
    expect(find.text('Upload Foto'), findsOneWidget);
    expect(find.text('Pilih Foto Avatar'), findsOneWidget);
    expect(find.text('Mulai Sekarang'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Pilih Avatar 2'));
    await tester.pump();
    await tester.enterText(
      find.byType(TextField).at(0),
      'Zachary Alpiana',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'zachary@email.com',
    );
    await tester.ensureVisible(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    // Now on Beranda with empty state
    expect(find.text('Zachary Alpiana 👋'), findsOneWidget);
    expect(find.text('Belum ada transaksi'), findsOneWidget);

    // Transaksi empty state
    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat transaksi'), findsOneWidget);

    // Dompet empty state
    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada akun dompet'), findsOneWidget);

    // Profil empty state
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada kategori'), findsOneWidget);
    expect(find.text('Tambah Kategori'), findsOneWidget);
  });

  testWidgets('E-Wallet Dashboard renders all sections and toggles balance', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();

    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Zachary Alpiana 👋'), findsOneWidget);

    expect(find.text('Rupiah Indonesia'), findsOneWidget);
    expect(find.text('Saldo Tersedia'), findsOneWidget);
    expect(find.text('••••••••'), findsOneWidget);
    expect(find.text('1.503.000'), findsNothing);
    expect(find.text('Isi Saldo'), findsOneWidget);
    expect(find.text('Pengeluaran Bulanan'), findsOneWidget);
    expect(find.text('Rp 1.025.000'), findsOneWidget);
    expect(find.text('Pemasukan Bulan Ini'), findsOneWidget);
    expect(find.text('Rp 8.500.000'), findsOneWidget);

    expect(find.text('Akses Cepat'), findsOneWidget);
    expect(find.text('Pindah Saldo'), findsOneWidget);
    expect(find.text('Pengeluaran'), findsOneWidget);
    expect(find.text('Pemasukan'), findsOneWidget);
    expect(find.text('Anggaran'), findsOneWidget);

    expect(find.text('Transaksi Terbaru'), findsOneWidget);
    expect(find.text('Lihat Semua'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsOneWidget);
    expect(find.text('-Rp 45.000'), findsOneWidget);
    expect(find.text('Freelance Desain UI'), findsOneWidget);
    expect(find.text('+Rp 2.500.000'), findsOneWidget);
    expect(find.text('GoRide ke Kantor'), findsOneWidget);
    expect(find.text('-Rp 28.000'), findsOneWidget);

    expect(find.text('🍽️'), findsOneWidget);
    expect(find.text('💰'), findsOneWidget);
    expect(find.text('🚗'), findsOneWidget);

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Dompet'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsWidgets);

    // Toggle balance visibility to show combined wallet balance
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEye));
    await tester.pumpAndSettle();
    expect(find.text('24.253.000'), findsOneWidget);
    expect(find.text('••••••••'), findsNothing);
    expect(findHugeIcon(HugeIcons.strokeRoundedEyeOff), findsOneWidget);

    // Toggle back to hidden
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEyeOff));
    await tester.pumpAndSettle();
    expect(find.text('••••••••'), findsOneWidget);
    expect(find.text('24.253.000'), findsNothing);

    // Header stays pinned at top when body scrolls
    final headerTopBefore =
        tester.getTopLeft(find.text('Zachary Alpiana 👋')).dy;
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    final headerTopAfter =
        tester.getTopLeft(find.text('Zachary Alpiana 👋')).dy;
    expect(headerTopAfter, equals(headerTopBefore));

    // Quick access 'Anggaran' shows Android-style Coming Soon toast
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedPiggyBank));
    await tester.pump();
    expect(find.text('Coming Soon'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Scan QR button also shows Coming Soon toast
    await tester.tap(find.bySemanticsLabel('Scan QR'));
    await tester.pump();
    expect(find.text('Coming Soon'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('Supports horizontal swipe/slide between tabs', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Dompet Saya'), findsOneWidget);
  });

  testWidgets('Dashboard renders cleanly on tablet and desktop widths', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();
    expect(find.text('Zachary Alpiana 👋'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();
    expect(find.text('Transaksi Terbaru'), findsOneWidget);
  });

  testWidgets('Transaction History renders, filters, and searches accurately', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Transaksi'), findsOneWidget);
    expect(find.text('Analitik Bulanan'), findsOneWidget);
    expect(find.text('Tahun ${DateTime.now().year}'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsWidgets);

    // Empty state card spans full card width matching HeroCardContainer
    expect(find.text('Tidak ada transaksi yang sesuai filter'), findsOneWidget);
    final analyticsSize = tester.getSize(find.text('Analitik Bulanan'));
    expect(analyticsSize.width, greaterThan(0));
    final emptyCardFinder = find.ancestor(
      of: find.text('Tidak ada transaksi yang sesuai filter'),
      matching: find.byType(Container),
    );
    expect(
      tester.getSize(emptyCardFinder.first).width,
      greaterThan(300),
    );

    // Reset default active month/year filter to inspect seeded 2024/2025 history
    await tester.tap(find.bySemanticsLabel('Filter Bulan dan Tahun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pump();
    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Tahun 2025'), findsOneWidget);

    // Tap month bar 'Jul' in analytics chart filters to Juli 2025
    await tester.tap(find.text('Jul'));
    await tester.pumpAndSettle();
    expect(find.text('Juli 2025'), findsOneWidget);
    expect(find.text('Internet IndiHome'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsNothing);

    // Tap 'Jul' again to clear month filter
    await tester.tap(find.text('Jul'));
    await tester.pumpAndSettle();
    expect(find.text('Kopi Kenangan'), findsOneWidget);

    // Filter by Bulan (Juli) via bottom sheet dropdown
    await tester.tap(find.bySemanticsLabel('Filter Bulan dan Tahun'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Periode'), findsOneWidget);
    await tester.tap(find.text('Semua Bulan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juli').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Internet IndiHome'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsNothing);

    // Reset Bulan & Filter by Tahun (2024) via bottom sheet dropdown
    await tester.tap(find.bySemanticsLabel('Filter Bulan dan Tahun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juli'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua Bulan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua Tahun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Bonus Akhir Tahun'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsNothing);

    // Reset all period filters
    await tester.tap(find.bySemanticsLabel('Filter Bulan dan Tahun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pump();
    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();

    // Filter by Pemasukan
    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();
    expect(find.text('Freelance Desain UI'), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsNothing);

    // Filter by Pengeluaran
    await tester.tap(find.text('Pengeluaran'));
    await tester.pumpAndSettle();
    expect(find.text('Freelance Desain UI'), findsNothing);
    expect(find.text('Kopi Kenangan'), findsOneWidget);

    // Reset to Semua and test search by category name
    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'makanan');
    await tester.pumpAndSettle();
    expect(find.text('Kopi Kenangan'), findsOneWidget);
    expect(find.text('Makan Siang Warteg'), findsOneWidget);
    expect(find.text('Freelance Desain UI'), findsNothing);

    // Empty state
    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada transaksi yang sesuai filter'), findsOneWidget);
  });

  testWidgets('Transaction History renders cleanly on tablet and desktop', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();
    await tester.tap(find.text('Lihat Semua'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);
  });

  testWidgets('My Wallet renders idn_finlogos and toggles all balances', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();

    expect(find.text('Dompet Saya'), findsOneWidget);
    expect(find.text('Total Saldo Gabungan'), findsOneWidget);
    expect(find.text('•••••••'), findsOneWidget);
    expect(find.text('Rp •••••••'), findsNWidgets(6));
    expect(find.text('24.253.000'), findsNothing);
    expect(find.text('Tambah Akun'), findsOneWidget);
    expect(find.text('Akun Terhubung'), findsOneWidget);
    expect(find.text('6 Akun'), findsOneWidget);

    expect(find.text('Uang Tunai'), findsOneWidget);
    expect(find.text('Kas Tunai – Dompet Fisik'), findsOneWidget);
    expect(find.text('SeaBank'), findsOneWidget);
    expect(find.text('Bank Central Asia'), findsOneWidget);
    expect(find.text('Bank Mandiri'), findsOneWidget);
    expect(find.text('Bank Jago'), findsOneWidget);
    expect(find.text('GoPay'), findsOneWidget);

    expect(
      find.byWidgetPredicate(
        (w) => w is SvgPicture && w.bytesLoader is SvgAssetLoader,
      ),
      findsNWidgets(6),
    );

    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEye));
    await tester.pumpAndSettle();
    expect(findHugeIcon(HugeIcons.strokeRoundedEyeOff), findsOneWidget);
    expect(find.text('24.253.000'), findsOneWidget);
    expect(find.text('Rp 1.503.000'), findsOneWidget);

    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEyeOff));
    await tester.pumpAndSettle();
    expect(find.text('•••••••'), findsOneWidget);
  });

  testWidgets('My Wallet renders cleanly on tablet and desktop widths', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();
    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();
    expect(find.text('Akun Terhubung'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();
    expect(find.text('Akun Terhubung'), findsOneWidget);
  });

  testWidgets('Profile screen renders all sections and triggers backup', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Zachary Alpiana'), findsOneWidget);
    expect(find.text('zachary.alpiana@email.com'), findsOneWidget);
    expect(find.text('Ubah'), findsOneWidget);

    // Open Edit Profile sheet and verify avatar picker is available
    await tester.tap(find.text('Ubah'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Profil'), findsOneWidget);
    expect(find.text('Pilih Foto Avatar'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Pilih Avatar 3'));
    await tester.pump();
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Akun Terhubung'), findsOneWidget);
    expect(find.text('6 Akun'), findsOneWidget);
    expect(find.text('Total Transaksi'), findsOneWidget);
    expect(find.text('14 Transaksi'), findsOneWidget);

    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Tambah'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Transportasi'), findsOneWidget);
    expect(find.text('Tagihan'), findsOneWidget);
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);

    // Add category using custom emoji picker
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Kategori'), findsOneWidget);
    expect(find.text('Emoji Kategori'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Kopi');
    await tester.tap(find.text('☕'));
    await tester.pump();
    await tester.ensureVisible(find.text('Simpan Kategori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Kategori'));
    await tester.pumpAndSettle();
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('☕'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Cadangan Data'), findsOneWidget);
    expect(find.text('Cadangan Cloud & Lokal'), findsOneWidget);
    expect(
      find.text('Terakhir dibackup: Hari ini, 10:30 WIB'),
      findsOneWidget,
    );
    expect(find.text('Tersinkron'), findsOneWidget);
    expect(find.text('Cadangkan Sekarang'), findsOneWidget);
    expect(find.text('Pulihkan Data'), findsOneWidget);

    // Verify SQLite export & restore round-trip preserves exact user data
    final backupBytes = (await tester.runAsync(() => store.exportBackupBytes()))!;
    expect(backupBytes.length, greaterThan(100));
    await tester.runAsync(() => store.recordBackup());
    await tester.pump();
    expect(find.textContaining('Terakhir dibackup: Baru saja,'), findsOneWidget);

    await tester.runAsync(
      () => store.addWallet(
        name: 'Temp Wallet',
        accountMasked: 'Temp – 999',
        initialBalance: 123000,
        type: 'E-Wallet',
        logoSlug: 'dana',
      ),
    );
    expect(store.wallets.length, 7);

    // Restore from the earlier backup removes Temp Wallet and restores 6 wallets
    await tester.runAsync(() => store.restoreFromBackupBytes(backupBytes));
    await tester.pump();
    expect(store.wallets.length, 6);
    expect(store.wallets.any((w) => w.name == 'Temp Wallet'), isFalse);

    // Reject invalid non-SQLite file
    Object? caughtError;
    await tester.runAsync(() async {
      try {
        await store.restoreFromBackupBytes(Uint8List.fromList([1, 2, 3, 4]));
      } catch (e) {
        caughtError = e;
      }
    });
    expect(caughtError, isA<FormatException>());
  });

  testWidgets('Profile renders cleanly on tablet and desktop widths', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Cadangan Data'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Cadangan Data'), findsOneWidget);
  });

  testWidgets('SQLite persistence: add expense and add wallet end-to-end', (
    WidgetTester tester,
  ) async {
    final store = await createTestStore();
    await tester.pumpWidget(EWalletApp(store: store));
    await tester.pump();

    // 1. Add Pengeluaran via Akses Cepat (tap button, not label)
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArrowUpRight01));
    await tester.pumpAndSettle();
    expect(find.text('Catat Pengeluaran'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).at(0),
      'Beli Buku Flutter',
    );
    await tester.enterText(find.byType(TextField).at(1), '103000');
    await tester.tap(find.text('Simpan Pengeluaran'));
    await tester.pumpAndSettle();

    expect(find.text('Beli Buku Flutter'), findsOneWidget);
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEye));
    await tester.pumpAndSettle();
    expect(find.text('24.150.000'), findsOneWidget);

    // Wait for Toast to dismiss before tapping bottom nav
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 2. Add Wallet via Dompet tab using idn_finlogos search picker
    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Akun Dompet'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'dana');
    await tester.pumpAndSettle();
    await tester.tap(find.text('DANA').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(3), '500000');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Simpan Akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Akun'));
    await tester.pumpAndSettle();
    expect(find.text('7 Akun'), findsOneWidget);
    expect(find.text('DANA'), findsOneWidget);

    // Verify new wallet balance links directly to Home's Saldo Tersedia
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('24.650.000'), findsOneWidget);

    // Return to Dompet, then tap DANA to edit & delete
    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('DANA'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DANA'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Dompet'), findsOneWidget);
    await tester.ensureVisible(find.text('Hapus Dompet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus Dompet'));
    await tester.pumpAndSettle();
    expect(find.text('6 Akun'), findsOneWidget);
    expect(find.text('DANA'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
