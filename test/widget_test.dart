import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sipustaka_mobile_707012400001/main.dart';
import 'package:sipustaka_mobile_707012400001/services/api_service.dart';

void main() {
  testWidgets('SiPustaka renders HomePage smoke test',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockClient = MockClient((request) async {
      return http.Response('[]', 200);
    });
    final api = ApiService(client: mockClient);

    await tester.pumpWidget(MyApp(api: api));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Tamu 👋'), findsOneWidget);
    expect(find.text('Katalog Buku'), findsOneWidget);
    expect(find.text('Peminjaman'), findsOneWidget);
  });
}
