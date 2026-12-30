import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/project.dart';
import '../models/experience.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client, String baseUrl = apiBaseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl/api/v1/$path/');

  Future<http.Response> _send(
    String path, {
    Map<String, dynamic>? data,
    String? token,
    bool post = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (post) 'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Token $token',
    };
    try {
      final response =
          await (post
                  ? _client.post(
                      _uri(path),
                      headers: headers,
                      body: jsonEncode(data ?? <String, dynamic>{}),
                    )
                  : _client.get(_uri(path), headers: headers))
              .timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = switch (response.statusCode) {
          400 => 'Permintaan tidak valid. Periksa isian atau kredensial.',
          401 => 'Sesi tidak valid. Silakan login kembali.',
          403 => 'Akun tidak memiliki izin untuk tindakan ini.',
          404 => 'Endpoint tidak ditemukan. Periksa URL backend.',
          _ => 'Server mengembalikan error (${response.statusCode}).',
        };
        throw ApiException(response.statusCode, message);
      }
      return response;
    } on TimeoutException {
      throw const ApiException(0, 'Waktu koneksi habis. Coba kembali.');
    } on http.ClientException {
      throw const ApiException(0, 'Tidak dapat terhubung ke backend.');
    }
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException(0, 'Respons server bukan JSON yang valid.');
    }
  }

  Future<List<Project>> getProjects() async {
    final decoded = _decode(await _send('projects'));
    if (decoded is! List) {
      throw const ApiException(0, 'Format daftar proyek tidak valid.');
    }
    return decoded
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final response = await _send(
      'projects',
      data: project.toJson(),
      token: token,
      post: true,
    );
    return Project.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<List<Experience>> getExperiences() async {
    final decoded = _decode(await _send('experiences'));
    if (decoded is! List) {
      throw const ApiException(0, 'Format daftar pengalaman tidak valid.');
    }
    return decoded
        .map((item) => Experience.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final response = await _send(
      'experiences',
      data: experience.toJson(),
      token: token,
      post: true,
    );
    return Experience.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _send(
      'auth/token',
      data: {'username': username, 'password': password},
      post: true,
    );
    final decoded = _decode(response);
    if (decoded is! Map<String, dynamic> ||
        decoded['token'] is! String ||
        (decoded['token'] as String).isEmpty) {
      throw const ApiException(0, 'Server tidak mengembalikan token.');
    }
    return decoded['token'] as String;
  }

  Future<void> logout({required String token}) async {
    await _send('auth/logout', token: token, post: true);
  }

  void close() => _client.close();
}
