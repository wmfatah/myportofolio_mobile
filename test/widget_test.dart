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
  testWidgets('Public Experience list and detail', (tester) async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers['authorization'], isNull);
        return http.Response(
          jsonEncode([
            {
              'id': 'uuid',
              'title': 'Research Assistant',
              'description': 'Research experience',
              'category': 'research',
              'category_display': 'Research',
              'is_ongoing': true,
            },
          ]),
          200,
        );
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.ensureVisible(find.text('Lihat Pengalaman'));
    await tester.tap(find.text('Lihat Pengalaman'));
    await tester.pumpAndSettle();
    expect(find.text('Research Assistant'), findsOneWidget);
    await tester.tap(find.text('Research Assistant'));
    await tester.pumpAndSettle();
    expect(find.text('Research experience'), findsOneWidget);
    expect(find.text('Sedang Berlangsung'), findsOneWidget);
  });
}
