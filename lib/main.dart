import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'state/normalized_mr_provider.dart';
import 'ui/normalized/norm_app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.publishableKey,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => NormalizedMrProvider()..init(),
      child: const ManajemenRisikoApp(),
    ),
  );
}

class ManajemenRisikoApp extends StatelessWidget {
  const ManajemenRisikoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Manajemen Risiko Multi-OPD — Pemda Lombok Tengah (SNI ISO 31000:2018)',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: const NormAppShell(),
    );
  }
}
