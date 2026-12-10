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

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Zachary Alpiana 👋'), findsOneWidget);

    expect(find.text('Indonesian IDR'), findsOneWidget);
    expect(find.text('Available Balance'), findsOneWidget);
    expect(find.text('1.503.000'), findsOneWidget);
    expect(find.text('Top up'), findsOneWidget);
    expect(find.text('Monthly Spending'), findsOneWidget);
    expect(find.text('IDR 4.000.000'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('IDR 2.000.000'), findsOneWidget);

    expect(find.text('Quick Access'), findsOneWidget);
    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Receive'), findsNWidgets(2));
    expect(find.text('Cash-out'), findsOneWidget);
    expect(find.text('Pay Bills'), findsOneWidget);

    expect(find.text('Recent Transaction'), findsOneWidget);
    expect(find.text('See All'), findsOneWidget);
    expect(find.text('Armando Broja'), findsOneWidget);
    expect(find.text('+\$350.00'), findsOneWidget);
    expect(find.text('Amanda G.'), findsOneWidget);
    expect(find.text('-\$100.00'), findsOneWidget);
    expect(find.text('Amazon Shopping'), findsOneWidget);
    expect(find.text('-\$96.00'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Transaction'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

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
    expect(find.text('Recent Transaction'), findsOneWidget);
  });

  testWidgets('Transaction History renders, filters, and searches accurately', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();

    // Navigate to Transaction tab via bottom nav
    await tester.tap(find.text('Transaction'));
    await tester.pump();

    expect(find.text('Transaction History'), findsOneWidget);
    expect(find.text('Total Income'), findsOneWidget);
    expect(find.text('+\$1,250.00'), findsOneWidget);
    expect(find.text('Total Spending'), findsOneWidget);
    expect(find.text('-\$486.00'), findsOneWidget);

    expect(find.text('Today • Aug 15, 2025'), findsOneWidget);
    expect(find.text('Yesterday • Aug 14, 2025'), findsOneWidget);
    expect(find.text('Armando Broja'), findsOneWidget);
    expect(find.text('Amanda G.'), findsOneWidget);
    expect(find.text('Amazon Shopping'), findsOneWidget);
    expect(find.text('BCA Virtual Account'), findsOneWidget);
    expect(find.text('PLN Electricity Bill'), findsOneWidget);
    expect(find.text('Starbucks Reserve'), findsOneWidget);

    // Filter by Income
    await tester.tap(find.text('Income'));
    await tester.pump();
    expect(find.text('Armando Broja'), findsOneWidget);
    expect(find.text('BCA Virtual Account'), findsOneWidget);
    expect(find.text('Amazon Shopping'), findsNothing);
    expect(find.text('Starbucks Reserve'), findsNothing);

    // Filter by Expense
    await tester.tap(find.text('Expense'));
    await tester.pump();
    expect(find.text('Armando Broja'), findsNothing);
    expect(find.text('Amazon Shopping'), findsOneWidget);
    expect(find.text('Starbucks Reserve'), findsOneWidget);

    // Reset to All and test search
    await tester.tap(find.text('All'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'amazon');
    await tester.pump();
    expect(find.text('Amazon Shopping'), findsOneWidget);
    expect(find.text('Armando Broja'), findsNothing);
    expect(find.text('Yesterday • Aug 14, 2025'), findsNothing);

    // Empty state
    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pump();
    expect(find.text('No transactions match your filter.'), findsOneWidget);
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
    await tester.tap(find.text('See All'));
    await tester.pump();
    expect(find.text('Transaction History'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Transaction History'), findsOneWidget);
  });

  testWidgets('My Wallet renders all accounts and toggles all balances', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();

    await tester.tap(find.text('Wallet'));
    await tester.pump();

    expect(find.text('My Wallet'), findsOneWidget);
    expect(find.text('Indonesian IDR'), findsOneWidget);
    expect(find.text('Total Combined Balance'), findsOneWidget);
    expect(find.text('24.253.000'), findsOneWidget);
    expect(find.text('Link Account'), findsOneWidget);
    expect(find.text('Connected Wallets'), findsOneWidget);
    expect(find.text('6 Accounts'), findsOneWidget);

    expect(find.text('Main Wallet'), findsOneWidget);
    expect(find.text('IDR 1.503.000'), findsOneWidget);
    expect(find.text('SeaBank'), findsOneWidget);
    expect(find.text('IDR 6.450.000'), findsOneWidget);
    expect(find.text('Bank Central Asia'), findsOneWidget);
    expect(find.text('IDR 9.800.000'), findsOneWidget);
    expect(find.text('Bank Mandiri'), findsOneWidget);
    expect(find.text('IDR 4.200.000'), findsOneWidget);
    expect(find.text('Bank Jago'), findsOneWidget);
    expect(find.text('IDR 1.650.000'), findsOneWidget);
    expect(find.text('GoPay'), findsOneWidget);
    expect(find.text('IDR 650.000'), findsOneWidget);

    // Toggle balance visibility for total & all 6 wallets
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEyeOff));
    await tester.pump();
    expect(findHugeIcon(HugeIcons.strokeRoundedEye), findsOneWidget);
    expect(find.text('24.253.000'), findsNothing);
    expect(find.text('•••••••'), findsOneWidget);
    expect(find.text('IDR •••••••'), findsNWidgets(6));

    // Toggle back
    await tester.tap(findHugeIcon(HugeIcons.strokeRoundedEye));
    await tester.pump();
    expect(find.text('24.253.000'), findsOneWidget);
    expect(find.text('IDR 1.503.000'), findsOneWidget);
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
    await tester.tap(find.text('Wallet'));
    await tester.pump();
    expect(find.text('Connected Wallets'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Connected Wallets'), findsOneWidget);
  });

  testWidgets('Profile screen renders all sections and triggers backup', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();

    await tester.tap(find.text('Profile'));
    await tester.pump();

    expect(find.text('Zachary Alpiana'), findsOneWidget);
    expect(find.text('zachary.alpiana@email.com'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);

    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Tambah'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Transportasi'), findsOneWidget);
    expect(find.text('Tagihan'), findsOneWidget);
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);

    expect(find.text('Backup Data'), findsOneWidget);
    expect(find.text('Cadangan Cloud & Lokal'), findsOneWidget);
    expect(
      find.text('Terakhir dibackup: Hari ini, 10:30 WIB'),
      findsOneWidget,
    );
    expect(find.text('Tersinkron'), findsOneWidget);
    expect(find.text('Backup Sekarang'), findsOneWidget);
    expect(find.text('Pulihkan Data'), findsOneWidget);

    await tester.ensureVisible(find.text('Backup Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backup Sekarang'));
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
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('Backup Data'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(const EWalletApp());
    await tester.pump();
    expect(find.text('Backup Data'), findsOneWidget);
  });
}
