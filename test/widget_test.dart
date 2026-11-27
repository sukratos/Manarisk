import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mr_app/main.dart';
import 'package:mr_app/state/normalized_mr_provider.dart';

void main() {
  testWidgets('Aplikasi MR Multi-OPD 3NF memuat data simulasi DINSOS 2026',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = NormalizedMrProvider();
    await provider.init();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const ManajemenRisikoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Dinas Sosial'), findsWidgets);
  });
}
