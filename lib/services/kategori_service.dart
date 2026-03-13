import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/create_kategori_dto.dart';
import '../models/kategori_dto.dart';
import '../models/update_kategori_dto.dart';

class KategoriService {
  KategoriService({String? baseUrl}) : _baseUrl = baseUrl ?? _defaultBaseUrl();

  static String _defaultBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:5034/api/kategoriler';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator uses 10.0.2.2; use your PC IP on physical device.
      return 'http://10.0.2.2:5034/api/kategoriler';
    }

    // iOS simulator / desktop fallback
    return 'http://localhost:5034/api/kategoriler';
  }

  final String _baseUrl;

  Uri _uri([String? path]) {
    if (path == null || path.isEmpty) {
      return Uri.parse(_baseUrl);
    }
    return Uri.parse('$_baseUrl/$path');
  }

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      };

  Future<List<KategoriDto>> fetchKategoriler() async {
    final response = await http.get(_uri());
    if (response.statusCode != 200) {
      throw Exception('Kategoriler alinamadi: ${response.statusCode}');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => KategoriDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<KategoriDto> createKategori(CreateKategoriDto dto) async {
    final response = await http.post(
      _uri(),
      headers: _headers,
      body: jsonEncode(dto.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Kategori eklenemedi: ${response.statusCode}');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    return KategoriDto.fromJson(data);
  }

  Future<KategoriDto> updateKategori(int id, UpdateKategoriDto dto) async {
    final response = await http.put(
      _uri('$id'),
      headers: _headers,
      body: jsonEncode(dto.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Kategori guncellenemedi: ${response.statusCode}');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    return KategoriDto.fromJson(data);
  }

  Future<void> deleteKategori(int id) async {
    final response = await http.delete(_uri('$id'));
    if (response.statusCode != 204) {
      throw Exception('Kategori silinemedi: ${response.statusCode}');
    }
  }
}
