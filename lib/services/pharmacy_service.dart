import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:medicine_reminder/models/models.dart';

class PharmacyService {
  static final PharmacyService _instance = PharmacyService._();
  factory PharmacyService() => _instance;
  PharmacyService._();

  /// Nöbetçi Eczane API ile çevredeki eczaneleri getirir.
  /// [radius]: metre cinsinden arama yarıçapı (varsayılan 3 km)
  Future<List<Pharmacy>> fetchNearby({
    required double lat,
    required double lng,
    int radius = 3000,
  }) async {
    final apiKey = dotenv.env['PHARMACY_API_KEY'] ?? '';
    final uri = Uri.parse(
      'https://api.nobetecza.com/v1/konum?lat=$lat&lng=$lng&radius=$radius',
    );

    final response = await http.get(
      uri,
      headers: {'X-API-Key': apiKey},
    ).timeout(const Duration(seconds: 15), onTimeout: () {
      throw Exception('API timed out (15s)');
    });

    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode} - ${response.body}');
    }

    // JSON parsing'i arka plana alarak ana thread'in (UI) donmasını engelle
    final Map<String, dynamic> json = await compute(_parseJson, response.body);
    
    if (json['success'] != true) {
      throw Exception('API returned unsuccessful response.');
    }

    final elements = (json['data'] as List<dynamic>?) ?? [];

    final pharmacies = elements.map((e) {
      final konum = e['konum'] as Map<String, dynamic>? ?? {};
      return Pharmacy(
        name: e['ad'] as String? ?? '',
        lat: (konum['lat'] as num?)?.toDouble() ?? 0.0,
        lng: (konum['lng'] as num?)?.toDouble() ?? 0.0,
        address: e['adres'] as String?,
      );
    }).toList();

    // Kullanıcıya mesafeye göre sırala (API zaten sıralı dönebilir ama garanti edelim)
    pharmacies.sort((a, b) {
      final da = _haversine(lat, lng, a.lat, a.lng);
      final db = _haversine(lat, lng, b.lat, b.lng);
      return da.compareTo(db);
    });

    return pharmacies;
  }


  /// Haversine formülü ile iki nokta arasındaki mesafe (metre)
  double distanceBetween(Pharmacy p, double userLat, double userLng) =>
      _haversine(userLat, userLng, p.lat, p.lng);

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000.0; // dünya yarıçapı (metre)
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * pi / 180;
}

Map<String, dynamic> _parseJson(String text) {
  return jsonDecode(text) as Map<String, dynamic>;
}
