import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/wallet_store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  final store = WalletStore();
  await store.init();
  runApp(EWalletApp(store: store));
}

class EWalletApp extends StatefulWidget {
  const EWalletApp({super.key, this.store});

  final WalletStore? store;

  @override
  State<EWalletApp> createState() => _EWalletAppState();
}

class _EWalletAppState extends State<EWalletApp> {
  late final WalletStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? WalletStore();
    if (!_store.isInitialized) {
      _store.init();
    }
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Acis: Money Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _store.hasProfile
                ? DashboardScreen(
                    key: const ValueKey<String>('dashboard'),
                    store: _store,
                  )
                : OnboardingScreen(
                    key: const ValueKey<String>('onboarding'),
                    store: _store,
                  ),
          );
        },
      ),
    );
  }
}
