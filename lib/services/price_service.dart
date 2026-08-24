import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/price_record.dart';

class PriceService {
  PriceService._();

  static final PriceService instance = PriceService._();

  static const String _cacheKey = 'cached_prices_v1';

  final Dio _dio = ApiClient.instance.dio;

  Future<List<PriceRecord>> getCachedPrices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map>()
          .map(
            (item) => PriceRecord.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PriceRecord>> getPrices() async {
    try {
      final response = await _dio.get(ApiConstants.pricesEndpoint);
      final records = _extractRecords(response.data);
      await _saveCache(records);
      return records;
    } on DioException catch (e) {
      final cached = await getCachedPrices();
      if (cached.isNotEmpty) return cached;

      throw Exception(
        e.response?.data?.toString() ??
            e.message ??
            'Unable to connect to the market server.',
      );
    }
  }

  List<PriceRecord> _extractRecords(dynamic data) {
    dynamic records;

    if (data is Map<String, dynamic>) {
      records = data['data'];

      if (records is Map<String, dynamic>) {
        records = records['prices'] ??
            records['records'] ??
            records['items'];
      }
    } else if (data is List) {
      records = data;
    }

    if (records is! List) {
      throw Exception('Unexpected API response format.');
    }

    return records
        .whereType<Map>()
        .map(
          (item) => PriceRecord.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<void> _saveCache(List<PriceRecord> records) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _cacheKey,
      jsonEncode(records.map((e) => e.toJson()).toList()),
    );
  }
}
