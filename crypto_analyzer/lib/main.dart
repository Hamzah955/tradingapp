import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'presentation/screens/portfolio_screen.dart';
import 'presentation/screens/analysis_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('candles');
  await Hive.openBox('settings');
  runApp(const ProviderScope(child: App()));
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.teal,
      textTheme: GoogleFonts.ibmPlexSansTextTheme(),
    );
    return MaterialApp(
      title: 'Crypto Analyzer',
      theme: theme,
      debugShowCheckedModeBanner: false,
      home: const Root(),
    );
  }
}

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  int idx = 0;
  @override
  Widget build(BuildContext context) {
    final pages = const [PortfolioScreen(), AnalysisScreen()];
    return Scaffold(
      body: SafeArea(child: pages[idx]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'الحساب'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'التحليل'),
        ],
      ),
    );
  }
}