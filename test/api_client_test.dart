import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

void main() {
  test('Project is decoded with integer ID and nullable optional URL', () {
    final project = Project.fromJson({
      'id': 7,
      'title': 'Demo',
      'description': 'Test',
      'technology': 'Flutter',
      'project_url': null,
    });
    expect(project.id, 7);
    expect(project.projectUrl, '');
    expect(project.toJson(), isNot(contains('id')));
    expect(project.toJson(), isNot(contains('star_count')));
  });

  test('Token login, authenticated create and logout', () async {
    final api = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        switch (request.url.path) {
          case '/api/v1/auth/token/':
            expect(jsonDecode(request.body)['username'], 'owner');
            return http.Response('{"token":"abc"}', 200);
          case '/api/v1/projects/':
            expect(request.headers['authorization'], 'Token abc');
            final data = jsonDecode(request.body) as Map<String, dynamic>;
            expect(data['technology'], 'Flutter');
            expect(data.containsKey('id'), isFalse);
            return http.Response(jsonEncode({...data, 'id': 3}), 201);
          case '/api/v1/auth/logout/':
            expect(request.headers['authorization'], 'Token abc');
            return http.Response('', 204);
          default:
            return http.Response('', 404);
        }
      }),
    );
    addTearDown(api.close);
    final auth = AuthState(api);
    addTearDown(auth.dispose);
    await auth.login('owner', 'password');
    expect(auth.isLoggedIn, isTrue);
    final created = await api.createProject(
      const Project(
        title: 'Title',
        description: 'Description',
        technology: 'Flutter',
      ),
      token: auth.token!,
    );
    expect(created.id, 3);
    await auth.logout();
    expect(auth.isLoggedIn, isFalse);
  });

  test('Non-2xx throws typed API error', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('', 401)),
    );
    addTearDown(api.close);
    await expectLater(
      api.getProjects(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
  });
  test(
    'Experience JSON excludes read-only fields and keeps nullable dates',
    () {
      final experience = Experience.fromJson({
        'id': 'b0c304cc-417b-4ee6-8e12-a3040f32538d',
        'title': 'Volunteer',
        'description': 'Community project',
        'category': 'volunteer',
        'thumbnail': null,
        'ended_at': null,
        'is_ongoing': true,
        'star_count': 2,
      });
      expect(experience.isOngoing, isTrue);
      expect(experience.toJson(), {
        'title': 'Volunteer',
        'description': 'Community project',
        'category': 'volunteer',
        'thumbnail': null,
        'ended_at': null,
      });
    },
  );

  test('Experience public GET and authenticated POST', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/experiences/');
        if (request.method == 'GET') {
          expect(request.headers['authorization'], isNull);
          return http.Response('[]', 200);
        }
        expect(request.headers['authorization'], 'Token valid');
        final data = jsonDecode(request.body) as Map<String, dynamic>;
        expect(data['category'], 'research');
        expect(data.containsKey('id'), isFalse);
        return http.Response(
          jsonEncode({...data, 'id': 'uuid', 'is_ongoing': true}),
          201,
        );
      }),
    );
    addTearDown(api.close);
    expect(await api.getExperiences(), isEmpty);
    final created = await api.createExperience(
      const Experience(
        title: 'Research',
        description: 'Lab',
        category: 'research',
      ),
      token: 'valid',
    );
    expect(created.id, 'uuid');
    expect(created.isOngoing, isTrue);
  });

  test('Failed remote logout still clears the local token', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('', 401)),
    );
    addTearDown(api.close);
    final auth = AuthState(api, initialToken: 'expired');
    addTearDown(auth.dispose);
    await expectLater(auth.logout(), throwsA(isA<ApiException>()));
    expect(auth.isLoggedIn, isFalse);
  });
}
