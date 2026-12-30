import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  testWidgets('Public Projects shows the list and details', (tester) async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.headers['Authorization'], isNull);
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'title': 'Portfolio Demo',
              'description': 'Project description',
              'technology': 'Flutter',
            },
          ]),
          200,
        );
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.tap(find.text('Lihat Proyek'));
    await tester.pumpAndSettle();
    expect(find.text('Portfolio Demo'), findsOneWidget);
    await tester.tap(find.text('Portfolio Demo'));
    await tester.pumpAndSettle();
    expect(find.text('Project description'), findsOneWidget);
    expect(find.text('Teknologi'), findsOneWidget);
  });

  testWidgets('Opening project form requires login', (tester) async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('', 500)),
    );
    addTearDown(api.close);
    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.tap(find.text('Tambah Proyek'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Username'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
  });
}
